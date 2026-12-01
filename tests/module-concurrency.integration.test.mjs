import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import pg from 'pg';

const enabled=process.env.RUN_POSTGRES_INTEGRATION==='1'&&Boolean(process.env.DATABASE_URL);
const integration=enabled?test:test.skip;
const pool=enabled?new pg.Pool({connectionString:process.env.DATABASE_URL,max:8,connectionTimeoutMillis:5000}):null;
test.after(async()=>{if(pool)await pool.end();});

async function facilityUser(label){
  const facility=randomUUID(),user=randomUUID(),code=`${label}${facility.slice(0,7)}`;
  await pool.query(`INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES($1,$2,$3,'active')`,[facility,code,`Synthetic ${label} Facility`]);
  await pool.query(`INSERT INTO platform.app_user(id,facility_id,username,display_name,status) VALUES($1,$2,$3,$4,'active')`,[user,facility,`u${user.slice(0,8)}`,`Synthetic ${label} User`]);
  return{facility,user};
}

integration('competing stock deductions cannot make quantity negative',async()=>{
  const{facility,user}=await facilityUser('STOCK');
  const medicine=randomUUID(),location=randomUUID(),lot=randomUUID();
  await pool.query(`INSERT INTO master_data.medicine(id,facility_id,code,generic_name,status) VALUES($1,$2,$3,'Synthetic Medicine','active')`,[medicine,facility,`M${medicine.slice(0,8)}`]);
  await pool.query(`INSERT INTO inventory.stock_location(id,facility_id,code,name,status) VALUES($1,$2,'MAIN','Synthetic Main','active')`,[location,facility]);
  await pool.query(`INSERT INTO inventory.stock_lot(id,facility_id,location_id,medicine_id,lot_number,quantity_on_hand,status) VALUES($1,$2,$3,$4,'SYNTHETIC-LOT',10,'active')`,[lot,facility,location,medicine]);
  const a=await pool.connect(),b=await pool.connect();
  try{
    await a.query('BEGIN');await b.query('BEGIN');
    const first=await a.query(`UPDATE inventory.stock_lot SET quantity_on_hand=quantity_on_hand-7,row_version=row_version+1 WHERE id=$1 AND facility_id=$2 AND quantity_on_hand>=7 RETURNING quantity_on_hand`,[lot,facility]);
    assert.equal(first.rowCount,1);
    const competing=b.query(`UPDATE inventory.stock_lot SET quantity_on_hand=quantity_on_hand-7,row_version=row_version+1 WHERE id=$1 AND facility_id=$2 AND quantity_on_hand>=7 RETURNING quantity_on_hand`,[lot,facility]);
    await new Promise(resolve=>setTimeout(resolve,100));await a.query('COMMIT');
    const second=await competing;await b.query('COMMIT');
    assert.equal(second.rowCount,0);
    const final=await pool.query(`SELECT quantity_on_hand FROM inventory.stock_lot WHERE id=$1`,[lot]);assert.equal(Number(final.rows[0].quantity_on_hand),3);
  }finally{await a.query('ROLLBACK').catch(()=>{});await b.query('ROLLBACK').catch(()=>{});a.release();b.release();}
});

integration('competing admissions cannot occupy the same bed',async()=>{
  const{facility,user}=await facilityUser('BED');
  const ward=randomUUID(),room=randomUUID(),bed=randomUUID();
  await pool.query(`INSERT INTO inpatient.ward(id,facility_id,code,name) VALUES($1,$2,'W1','Synthetic Ward')`,[ward,facility]);
  await pool.query(`INSERT INTO inpatient.room(id,facility_id,ward_id,code,accommodation_class) VALUES($1,$2,$3,'R1','general')`,[room,facility,ward]);
  await pool.query(`INSERT INTO inpatient.bed(id,facility_id,room_id,code) VALUES($1,$2,$3,'B1')`,[bed,facility,room]);
  const admissions=[];
  for(let i=1;i<=2;i++){
    const patient=randomUUID(),encounter=randomUUID(),admission=randomUUID();
    await pool.query(`INSERT INTO patient.patient(id,facility_id,mrn,status) VALUES($1,$2,$3,'active')`,[patient,facility,`SYN-BED-${i}-${patient.slice(0,5)}`]);
    await pool.query(`INSERT INTO encounter.encounter(id,facility_id,patient_id,encounter_no,encounter_type) VALUES($1,$2,$3,$4,'INPATIENT')`,[encounter,facility,patient,`SYN-E-${i}-${encounter.slice(0,5)}`]);
    await pool.query(`INSERT INTO inpatient.admission(id,facility_id,patient_id,encounter_id,admission_no,admission_type,attending_user_id) VALUES($1,$2,$3,$4,$5,'elective',$6)`,[admission,facility,patient,encounter,`SYN-A-${i}-${admission.slice(0,5)}`,user]);admissions.push(admission);
  }
  const a=await pool.connect(),b=await pool.connect();
  try{
    await a.query('BEGIN');await b.query('BEGIN');
    await a.query(`INSERT INTO inpatient.bed_assignment(facility_id,admission_id,bed_id,assignment_type,assigned_by) VALUES($1,$2,$3,'admission',$4)`,[facility,admissions[0],bed,user]);
    const competing=b.query(`INSERT INTO inpatient.bed_assignment(facility_id,admission_id,bed_id,assignment_type,assigned_by) VALUES($1,$2,$3,'admission',$4)`,[facility,admissions[1],bed,user]);
    await new Promise(resolve=>setTimeout(resolve,100));await a.query('COMMIT');
    await assert.rejects(competing,error=>error?.code==='23505');await b.query('ROLLBACK');
    const active=await pool.query(`SELECT count(*)::int count FROM inpatient.bed_assignment WHERE bed_id=$1 AND ended_at IS NULL`,[bed]);assert.equal(active.rows[0].count,1);
  }finally{await a.query('ROLLBACK').catch(()=>{});await b.query('ROLLBACK').catch(()=>{});a.release();b.release();}
});

integration('competing cashier receipts preserve facility uniqueness',async()=>{
  const{facility,user}=await facilityUser('CASH');const patient=randomUUID();
  await pool.query(`INSERT INTO patient.patient(id,facility_id,mrn,status) VALUES($1,$2,$3,'active')`,[patient,facility,`SYN-CASH-${patient.slice(0,6)}`]);
  const receipt=`SYN-R-${randomUUID().slice(0,8)}`,a=await pool.connect(),b=await pool.connect();
  try{
    await a.query('BEGIN');await b.query('BEGIN');
    await a.query(`INSERT INTO billing.payment(facility_id,patient_id,receipt_no,amount,method,received_by) VALUES($1,$2,$3,100,'cash',$4)`,[facility,patient,receipt,user]);
    const competing=b.query(`INSERT INTO billing.payment(facility_id,patient_id,receipt_no,amount,method,received_by) VALUES($1,$2,$3,50,'cash',$4)`,[facility,patient,receipt,user]).then(()=>null).catch(error=>error);
    await new Promise(resolve=>setTimeout(resolve,100));await a.query('COMMIT');
    const error=await competing;assert.equal(error?.code,'23505');await b.query('ROLLBACK');
  }finally{await a.query('ROLLBACK').catch(()=>{});await b.query('ROLLBACK').catch(()=>{});a.release();b.release();}
});

integration('revoked sessions and ended roles are excluded from active authorization',async()=>{
  const{facility,user}=await facilityUser('AUTH');const session=randomUUID(),role=randomUUID();
  await pool.query(`INSERT INTO platform.user_session(id,facility_id,user_id,token_hash,expires_at) VALUES($1::uuid,$2,$3,encode(digest(($1::uuid)::text,'sha256'),'hex'),now()+interval '1 hour')`,[session,facility,user]);
  await pool.query(`UPDATE platform.user_session SET revoked_at=now(),revoke_reason='synthetic test' WHERE id=$1`,[session]);
  const activeSession=await pool.query(`SELECT id FROM platform.user_session WHERE id=$1 AND revoked_at IS NULL AND expires_at>now()`,[session]);assert.equal(activeSession.rowCount,0);
  await pool.query(`INSERT INTO platform.role(id,facility_id,code,name) VALUES($1,$2,'SYN_ROLE','Synthetic Role')`,[role,facility]);
  const assignment=await pool.query(`INSERT INTO platform.user_role(facility_id,user_id,role_id) VALUES($1,$2,$3) RETURNING id`,[facility,user,role]);
  await pool.query(`UPDATE platform.user_role SET ends_at=now() WHERE id=$1`,[assignment.rows[0].id]);
  const activeRole=await pool.query(`SELECT id FROM platform.user_role WHERE user_id=$1 AND facility_id=$2 AND starts_at<=now() AND (ends_at IS NULL OR ends_at>now())`,[user,facility]);assert.equal(activeRole.rowCount,0);
});

integration('failed multi-write operation leaves no partial audit evidence',async()=>{
  const{facility,user}=await facilityUser('ROLLBACK');const correlation=randomUUID();const client=await pool.connect();
  try{
    await client.query('BEGIN');
    await client.query(`INSERT INTO platform.audit_event(facility_id,actor_id,action,resource_type,resource_id,outcome,correlation_id) VALUES($1,$2,'synthetic.rollback','test',$3,'success',$4)`,[facility,user,randomUUID(),correlation]);
    await client.query('ROLLBACK');
    const evidence=await pool.query(`SELECT id FROM platform.audit_event WHERE correlation_id=$1`,[correlation]);assert.equal(evidence.rowCount,0);
  }finally{await client.query('ROLLBACK').catch(()=>{});client.release();}
});
