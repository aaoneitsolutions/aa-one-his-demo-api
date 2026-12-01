BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('046','synthetic OPD and inpatient billing demonstration journeys') ON CONFLICT DO NOTHING;

DO $$
DECLARE
  f uuid; u uuid; p1 uuid; p2 uuid; e1 uuid; e2 uuid; d1 uuid; d2 uuid;
  a1 uuid; a2 uuid; inv1 uuid; inv2 uuid; c uuid; cov1 uuid; cov2 uuid;
  soa1 uuid; soa2 uuid; ward_key uuid; room_key uuid; bed_key uuid; adm_key uuid;
  cv_icd uuid; cv_rvs uuid; cx uuid; svc uuid;
BEGIN
  SELECT id INTO f FROM platform.facility WHERE facility_code='DEMO-QZ' LIMIT 1;
  SELECT id INTO u FROM platform.app_user WHERE facility_id=f AND username='demo.admin' LIMIT 1;
  IF f IS NULL OR u IS NULL THEN RAISE EXCEPTION 'Synthetic facility or demo administrator is not ready'; END IF;

  INSERT INTO master_data.service_item(facility_id,code,name,service_type)
    VALUES (f,'OPD-CONSULT','General Medicine Consultation','consultation'),
           (f,'CBC','Complete Blood Count','laboratory'),
           (f,'XR-CHEST','Chest X-ray, two views','radiology'),
           (f,'OR-APP','Appendectomy operating room service','surgery'),
           (f,'ROOM-PRIVATE','Private room per day','accommodation')
    ON CONFLICT(facility_id,code) DO UPDATE SET name=EXCLUDED.name,service_type=EXCLUDED.service_type;
  SELECT id INTO svc FROM master_data.service_item WHERE facility_id=f AND code='OPD-CONSULT';

  INSERT INTO patient.patient(facility_id,mrn,birth_date,sex_at_birth,created_by)
    VALUES(f,'DEMO-OPD-0001','1990-04-18','female',u)
    ON CONFLICT(facility_id,mrn) DO NOTHING;
  SELECT id INTO p1 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-OPD-0001';
  INSERT INTO patient.patient_name(patient_id,family,given,middle)
    SELECT p1,'Santos','Maria','Luz' WHERE NOT EXISTS (SELECT 1 FROM patient.patient_name WHERE patient_id=p1 AND family='Santos' AND given='Maria');
  INSERT INTO patient.registration_profile(patient_id,facility_id) VALUES (p1,f) ON CONFLICT (patient_id) DO NOTHING;
  UPDATE patient.registration_profile SET philhealth_no='PH-DEMO-0001',hmo_name='Maxicare (Synthetic)',hmo_member_no='HMO-DEMO-0001' WHERE patient_id=p1;

  INSERT INTO patient.patient(facility_id,mrn,birth_date,sex_at_birth,created_by)
    VALUES(f,'DEMO-IPD-0001','1985-09-02','male',u)
    ON CONFLICT(facility_id,mrn) DO NOTHING;
  SELECT id INTO p2 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-IPD-0001';
  INSERT INTO patient.patient_name(patient_id,family,given,middle)
    SELECT p2,'Cruz','Daniel','Reyes' WHERE NOT EXISTS (SELECT 1 FROM patient.patient_name WHERE patient_id=p2 AND family='Cruz' AND given='Daniel');
  INSERT INTO patient.registration_profile(patient_id,facility_id) VALUES (p2,f) ON CONFLICT (patient_id) DO NOTHING;
  UPDATE patient.registration_profile SET philhealth_no='PH-DEMO-0002',hmo_name='Intellicare (Synthetic)',hmo_member_no='HMO-DEMO-0002' WHERE patient_id=p2;

  INSERT INTO encounter.encounter(facility_id,patient_id,encounter_no,encounter_type,status,started_at,ended_at)
    VALUES(f,p1,'DEMO-OPD-2026-0001','OPD','completed','2026-11-30 08:30+08','2026-11-30 10:00+08')
    ON CONFLICT(facility_id,encounter_no) DO NOTHING;
  SELECT id INTO e1 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-OPD-2026-0001';
  INSERT INTO encounter.encounter(facility_id,patient_id,encounter_no,encounter_type,status,started_at,ended_at)
    VALUES(f,p2,'DEMO-IPD-2026-0001','INPATIENT','completed','2026-11-26 14:00+08','2026-11-30 11:00+08')
    ON CONFLICT(facility_id,encounter_no) DO NOTHING;
  SELECT id INTO e2 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-IPD-2026-0001';

  SELECT v.id INTO cv_icd FROM master_data.code_version v JOIN master_data.code_system s ON s.id=v.code_system_id WHERE s.coding_scheme='ICD10' AND v.version='DEMO-2026' LIMIT 1;
  SELECT v.id INTO cv_rvs FROM master_data.code_version v JOIN master_data.code_system s ON s.id=v.code_system_id WHERE s.coding_scheme='RVS' AND v.version='DEMO-2026' LIMIT 1;
  SELECT id INTO cx FROM master_data.concept WHERE code_version_id=cv_icd AND code='J06.9';
  IF cx IS NOT NULL AND NOT EXISTS (SELECT 1 FROM clinical.encounter_diagnosis WHERE encounter_id=e1 AND diagnosis_type='principal') THEN
    INSERT INTO clinical.encounter_diagnosis(facility_id,patient_id,encounter_id,concept_id,code_version_id,code_snapshot,display_snapshot,diagnosis_type,coded_by)
      SELECT f,p1,e1,cx,cv_icd,'J06.9','Acute upper respiratory infection, unspecified','principal',u;
  END IF;
  SELECT id INTO cx FROM master_data.concept WHERE code_version_id=cv_icd AND code='K35.80';
  IF cx IS NOT NULL AND NOT EXISTS (SELECT 1 FROM clinical.encounter_diagnosis WHERE encounter_id=e2 AND diagnosis_type='principal') THEN
    INSERT INTO clinical.encounter_diagnosis(facility_id,patient_id,encounter_id,concept_id,code_version_id,code_snapshot,display_snapshot,diagnosis_type,coded_by)
      SELECT f,p2,e2,cx,cv_icd,'K35.80','Acute appendicitis, unspecified','principal',u;
  END IF;
  SELECT id INTO cx FROM master_data.concept WHERE code_version_id=cv_rvs AND code='44625';
  IF cx IS NOT NULL AND NOT EXISTS (SELECT 1 FROM clinical.encounter_procedure WHERE encounter_id=e2) THEN
    INSERT INTO clinical.encounter_procedure(facility_id,patient_id,encounter_id,concept_id,code_version_id,code_snapshot,display_snapshot,performed_at,coded_by)
      SELECT f,p2,e2,cx,cv_rvs,'44625','Appendectomy procedure (synthetic RVS example)','2026-11-27 09:00+08',u;
  END IF;

  INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at,attestation,signed_content_sha256)
    SELECT f,p1,e1,'progress','OPD consultation note','Synthetic demonstration: cough and fever for two days; oral hydration and follow-up advice provided.','signed',u,u,'2026-11-30 09:45+08','Synthetic demo attestation','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
    WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e1 AND title='OPD consultation note');
  INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at,attestation,signed_content_sha256)
    SELECT f,p2,e2,'operative','Surgery and discharge note','Synthetic demonstration: laparoscopic appendectomy completed without complication; discharge plan reviewed.','signed',u,u,'2026-11-30 10:30+08','Synthetic demo attestation','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'
    WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND title='Surgery and discharge note');

  INSERT INTO inpatient.ward(facility_id,code,name) VALUES(f,'DEMO-SURG','Demo Surgical Ward') ON CONFLICT(facility_id,code) DO NOTHING;
  SELECT w.id INTO ward_key FROM inpatient.ward w WHERE w.facility_id=f AND w.code='DEMO-SURG';
  INSERT INTO inpatient.room(facility_id,ward_id,code,accommodation_class) VALUES(f,ward_key,'DEMO-201','private') ON CONFLICT(facility_id,ward_id,code) DO NOTHING;
  SELECT r.id INTO room_key FROM inpatient.room r WHERE r.facility_id=f AND r.ward_id=ward_key AND r.code='DEMO-201';
  INSERT INTO inpatient.bed(facility_id,room_id,code,status) VALUES(f,room_key,'BED-01','available') ON CONFLICT(facility_id,room_id,code) DO NOTHING;
  SELECT b.id INTO bed_key FROM inpatient.bed b WHERE b.facility_id=f AND b.room_id=room_key AND b.code='BED-01';
  INSERT INTO inpatient.admission(facility_id,patient_id,encounter_id,admission_no,admitted_at,discharged_at,admission_type,status,attending_user_id)
    VALUES(f,p2,e2,'DEMO-ADM-2026-0001','2026-11-26 14:00+08','2026-11-30 11:00+08','emergency','discharged',u)
    ON CONFLICT(facility_id,admission_no) DO NOTHING;
  SELECT a.id INTO adm_key FROM inpatient.admission a WHERE a.facility_id=f AND a.admission_no='DEMO-ADM-2026-0001';
  INSERT INTO inpatient.bed_assignment(facility_id,admission_id,bed_id,assignment_type,started_at,ended_at,assigned_by,ended_by)
    SELECT f,adm_key,bed_key,'admission','2026-11-26 14:15+08','2026-11-30 11:00+08',u,u WHERE NOT EXISTS (SELECT 1 FROM inpatient.bed_assignment ba WHERE ba.admission_id=adm_key);

  INSERT INTO billing.account(facility_id,patient_id) VALUES(f,p1) ON CONFLICT(facility_id,patient_id) DO NOTHING;
  INSERT INTO billing.account(facility_id,patient_id) VALUES(f,p2) ON CONFLICT(facility_id,patient_id) DO NOTHING;
  SELECT id INTO a1 FROM billing.account WHERE facility_id=f AND patient_id=p1;
  SELECT id INTO a2 FROM billing.account WHERE facility_id=f AND patient_id=p2;
  INSERT INTO billing.charge(facility_id,account_id,patient_id,encounter_id,charge_code,description,quantity,unit_price,status,charged_by)
    SELECT f,a1,p1,e1,'OPD-CONSULT','General medicine consultation',1,800,'billed',u WHERE NOT EXISTS (SELECT 1 FROM billing.charge WHERE encounter_id=e1 AND charge_code='OPD-CONSULT');
  INSERT INTO billing.charge(facility_id,account_id,patient_id,encounter_id,charge_code,description,quantity,unit_price,status,charged_by)
    SELECT f,a1,p1,e1,'CBC','Complete blood count',1,550,'billed',u WHERE NOT EXISTS (SELECT 1 FROM billing.charge WHERE encounter_id=e1 AND charge_code='CBC');
  INSERT INTO billing.charge(facility_id,account_id,patient_id,encounter_id,charge_code,description,quantity,unit_price,status,charged_by)
    SELECT f,a2,p2,e2,'ROOM-PRIVATE','Private room accommodation (4 days)',4,4000,'billed',u WHERE NOT EXISTS (SELECT 1 FROM billing.charge WHERE encounter_id=e2 AND charge_code='ROOM-PRIVATE');
  INSERT INTO billing.charge(facility_id,account_id,patient_id,encounter_id,charge_code,description,quantity,unit_price,status,charged_by)
    SELECT f,a2,p2,e2,'OR-APP','Operating room and appendectomy service',1,65000,'billed',u WHERE NOT EXISTS (SELECT 1 FROM billing.charge WHERE encounter_id=e2 AND charge_code='OR-APP');
  INSERT INTO billing.invoice(facility_id,account_id,patient_id,invoice_no,status,gross_amount,discount_amount,net_amount,paid_amount,issued_by)
    SELECT f,a1,p1,'DEMO-INV-OPD-0001','partially_paid',1350,0,1350,350,u WHERE NOT EXISTS (SELECT 1 FROM billing.invoice WHERE facility_id=f AND invoice_no='DEMO-INV-OPD-0001');
  INSERT INTO billing.invoice(facility_id,account_id,patient_id,invoice_no,status,gross_amount,discount_amount,net_amount,paid_amount,issued_by)
    SELECT f,a2,p2,'DEMO-INV-IPD-0001','partially_paid',81000,0,81000,15000,u WHERE NOT EXISTS (SELECT 1 FROM billing.invoice WHERE facility_id=f AND invoice_no='DEMO-INV-IPD-0001');
  SELECT id INTO inv1 FROM billing.invoice WHERE facility_id=f AND invoice_no='DEMO-INV-OPD-0001';
  SELECT id INTO inv2 FROM billing.invoice WHERE facility_id=f AND invoice_no='DEMO-INV-IPD-0001';
  INSERT INTO claims.coverage(facility_id,patient_id,payer_code,member_identifier,member_name,relationship,status,verified_at,verified_by)
    VALUES(f,p1,'PHILHEALTH','PH-DEMO-0001','Maria Luz Santos','member','active',now(),u) ON CONFLICT(facility_id,payer_code,member_identifier,patient_id) DO NOTHING;
  INSERT INTO claims.coverage(facility_id,patient_id,payer_code,member_identifier,member_name,relationship,status,verified_at,verified_by)
    VALUES(f,p1,'MAXICARE','HMO-DEMO-0001','Maria Luz Santos','member','active',now(),u) ON CONFLICT(facility_id,payer_code,member_identifier,patient_id) DO NOTHING;
  INSERT INTO claims.coverage(facility_id,patient_id,payer_code,member_identifier,member_name,relationship,status,verified_at,verified_by)
    VALUES(f,p2,'PHILHEALTH','PH-DEMO-0002','Daniel Reyes Cruz','member','active',now(),u) ON CONFLICT(facility_id,payer_code,member_identifier,patient_id) DO NOTHING;
  INSERT INTO claims.coverage(facility_id,patient_id,payer_code,member_identifier,member_name,relationship,status,verified_at,verified_by)
    VALUES(f,p2,'INTELLICARE','HMO-DEMO-0002','Daniel Reyes Cruz','member','active',now(),u) ON CONFLICT(facility_id,payer_code,member_identifier,patient_id) DO NOTHING;
  SELECT id INTO cov1 FROM claims.coverage WHERE facility_id=f AND patient_id=p1 AND payer_code='PHILHEALTH';
  SELECT id INTO cov2 FROM claims.coverage WHERE facility_id=f AND patient_id=p2 AND payer_code='PHILHEALTH';
  INSERT INTO claims.claim(facility_id,patient_id,encounter_id,invoice_id,coverage_id,claim_no,status,total_claim_amount,clinical_snapshot,financial_snapshot,prepared_by)
    SELECT f,p1,e1,inv1,cov1,'DEMO-CLM-OPD-0001','ready_for_export',500,jsonb_build_object('diagnosis','J06.9'),jsonb_build_object('gross',1350,'philhealth_demo',500,'hmo_demo',250),u WHERE NOT EXISTS (SELECT 1 FROM claims.claim WHERE claim_no='DEMO-CLM-OPD-0001');
  INSERT INTO claims.claim(facility_id,patient_id,encounter_id,invoice_id,coverage_id,claim_no,status,total_claim_amount,clinical_snapshot,financial_snapshot,prepared_by)
    SELECT f,p2,e2,inv2,cov2,'DEMO-CLM-IPD-0001','ready_for_export',44625,jsonb_build_object('diagnosis','K35.80','procedure','44625'),jsonb_build_object('gross',81000,'philhealth_demo',44625,'hmo_demo',12000),u WHERE NOT EXISTS (SELECT 1 FROM claims.claim WHERE claim_no='DEMO-CLM-IPD-0001');
END $$;
COMMIT;
