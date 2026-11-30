import pg from'pg';
if(process.env.NODE_ENV==='production')throw new Error('Synthetic intake seeding is prohibited in production');
if(!process.env.DATABASE_URL)throw new Error('Missing DATABASE_URL');
const facility='10000000-0000-4000-8000-000000000001';
const patients=[
 ['30000000-0000-4000-8000-000000000011','DEMO-OPD-001','Reyes','Ana','Synthetic','1988-04-12','female','09170000011','Lucena City, Quezon'],
 ['30000000-0000-4000-8000-000000000012','DEMO-ER-001','Cruz','Miguel','Synthetic','1976-09-22','male','09170000012','Sariaya, Quezon'],
 ['30000000-0000-4000-8000-000000000013','DEMO-IPD-001','Garcia','Lorna','Synthetic','1965-02-08','female','09170000013','Tayabas City, Quezon'],
 ['30000000-0000-4000-8000-000000000014','DEMO-DX-001','Mendoza','Paolo','Synthetic','1994-07-30','male','09170000014','Candelaria, Quezon'],
 ['30000000-0000-4000-8000-000000000015','DEMO-PED-001','Bautista','Sofia','Synthetic','2018-11-05','female','09170000015','Pagbilao, Quezon']
];
const pool=new pg.Pool({connectionString:process.env.DATABASE_URL}),c=await pool.connect();
try{await c.query('BEGIN');for(const [id,mrn,family,given,middle,birth,sex,mobile,address] of patients){await c.query(`INSERT INTO patient.patient(id,facility_id,mrn,birth_date,sex_at_birth) VALUES($1,$2,$3,$4,$5) ON CONFLICT(id) DO UPDATE SET mrn=EXCLUDED.mrn,birth_date=EXCLUDED.birth_date,sex_at_birth=EXCLUDED.sex_at_birth`,[id,facility,mrn,birth,sex]);await c.query(`INSERT INTO patient.patient_name(patient_id,family,given,middle) SELECT $1,$2,$3,$4 WHERE NOT EXISTS(SELECT 1 FROM patient.patient_name WHERE patient_id=$1)`,[id,family,given,middle]);await c.query(`INSERT INTO patient.registration_profile(patient_id,facility_id,mobile,address_text,emergency_contact) VALUES($1,$2,$3,$4,'Synthetic demo contact') ON CONFLICT(patient_id) DO UPDATE SET mobile=EXCLUDED.mobile,address_text=EXCLUDED.address_text,updated_at=now()`,[id,facility,mobile,address]);}await c.query('COMMIT');console.log(`Seeded ${patients.length} synthetic intake patients`);}catch(e){await c.query('ROLLBACK');throw e;}finally{c.release();await pool.end();}
