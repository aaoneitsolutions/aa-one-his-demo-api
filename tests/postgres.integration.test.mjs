import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import pg from 'pg';

const enabled=process.env.RUN_POSTGRES_INTEGRATION==='1'&&Boolean(process.env.DATABASE_URL);
const integration=enabled?test:test.skip;
const pool=enabled?new pg.Pool({connectionString:process.env.DATABASE_URL,max:6,connectionTimeoutMillis:5000}):null;

test.after(async()=>{if(pool)await pool.end();});

integration('all thirty-six migrations are recorded',async()=>{
  const result=await pool.query(`SELECT version FROM platform.schema_migration WHERE version BETWEEN '001' AND '036' ORDER BY version`);
  assert.deepEqual(result.rows.map(row=>row.version),Array.from({length:36},(_,index)=>String(index+1).padStart(3,'0')));
});

integration('composite foreign keys reject cross-facility clinical relationships',async()=>{
  const client=await pool.connect();
  try{
    await client.query('BEGIN');
    const f1=randomUUID(),f2=randomUUID(),patient=randomUUID();
    await client.query(`INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES($1,$2,'Synthetic Integration A','active'),($3,$4,'Synthetic Integration B','active')`,[f1,`I${f1.slice(0,8)}`,f2,`I${f2.slice(0,8)}`]);
    await client.query(`INSERT INTO patient.patient(id,facility_id,mrn,status) VALUES($1,$2,'SYNTHETIC-001','active')`,[patient,f1]);
    await client.query('SAVEPOINT cross_facility');
    await assert.rejects(client.query(`INSERT INTO encounter.encounter(facility_id,patient_id,encounter_no,encounter_type) VALUES($1,$2,'SYNTHETIC-E1','OPD')`,[f2,patient]),error=>error?.code==='23503');
    await client.query('ROLLBACK TO SAVEPOINT cross_facility');
    await client.query('ROLLBACK');
  }finally{client.release();}
});

integration('competing idempotency claims permit exactly one winner',async()=>{
  const facility=randomUUID(),key=randomUUID(),code=`C${facility.slice(0,8)}`;
  await pool.query(`INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES($1,$2,'Synthetic Concurrency Facility','active')`,[facility,code]);
  const first=await pool.connect(),second=await pool.connect();
  try{
    await first.query('BEGIN');await second.query('BEGIN');
    await first.query(`INSERT INTO platform.idempotency_record(facility_id,idempotency_key,operation,request_hash) VALUES($1,$2,'integration.concurrent',repeat('a',64))`,[facility,key]);
    const competing=second.query(`INSERT INTO platform.idempotency_record(facility_id,idempotency_key,operation,request_hash) VALUES($1,$2,'integration.concurrent',repeat('b',64))`,[facility,key]).then(()=>null).catch(error=>error);
    await new Promise(resolve=>setTimeout(resolve,100));
    await first.query('COMMIT');
    const error=await competing;assert.equal(error?.code,'23505');
    await second.query('ROLLBACK');
    const count=await pool.query(`SELECT count(*)::int AS count FROM platform.idempotency_record WHERE facility_id=$1 AND idempotency_key=$2`,[facility,key]);
    assert.equal(count.rows[0].count,1);
  }finally{
    await first.query('ROLLBACK').catch(()=>{});await second.query('ROLLBACK').catch(()=>{});first.release();second.release();
    await pool.query(`DELETE FROM platform.idempotency_record WHERE facility_id=$1`,[facility]);
    await pool.query(`DELETE FROM platform.facility WHERE id=$1`,[facility]);
  }
});

integration('assurance evidence enforces synthetic data and independent decisions',async()=>{
  const client=await pool.connect();
  try{
    await client.query('BEGIN');
    const facility=randomUUID(),user=randomUUID(),run=randomUUID(),code=`A${facility.slice(0,8)}`;
    await client.query(`INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES($1,$2,'Synthetic Assurance Facility','active')`,[facility,code]);
    await client.query(`INSERT INTO platform.app_user(id,facility_id,username,display_name,status) VALUES($1,$2,$3,'Synthetic Executor','active')`,[user,facility,`u${user.slice(0,8)}`]);
    await client.query('SAVEPOINT real_data');
    await assert.rejects(client.query(`INSERT INTO assurance.acceptance_run(id,facility_id,release_version,environment,started_at,status,synthetic_data_only,executed_by,correlation_id) VALUES($1,$2,'1.1.0','test',now(),'running',false,$3,$4)`,[run,facility,user,randomUUID()]),error=>error?.code==='23514');
    await client.query('ROLLBACK TO SAVEPOINT real_data');
    await client.query(`INSERT INTO assurance.acceptance_run(id,facility_id,release_version,environment,started_at,status,synthetic_data_only,executed_by,correlation_id) VALUES($1,$2,'1.1.0','test',now(),'passed',true,$3,$4)`,[run,facility,user,randomUUID()]);
    await client.query('SAVEPOINT self_approval');
    await assert.rejects(client.query(`INSERT INTO assurance.release_decision(facility_id,run_id,decision,rationale,decided_by,executed_by,correlation_id) VALUES($1,$2,'approved','Synthetic test',$3,$3,$4)`,[facility,run,user,randomUUID()]),error=>error?.code==='23514');
    await client.query('ROLLBACK TO SAVEPOINT self_approval');
    await client.query('ROLLBACK');
  }finally{client.release();}
});
