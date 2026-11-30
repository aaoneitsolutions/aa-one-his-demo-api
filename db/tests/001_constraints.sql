\set ON_ERROR_STOP on
BEGIN;
DO $$
DECLARE f1 uuid := gen_random_uuid(); f2 uuid := gen_random_uuid(); p1 uuid := gen_random_uuid(); u1 uuid := gen_random_uuid();
 e1 uuid := gen_random_uuid(); o1 uuid := gen_random_uuid(); r1 uuid := gen_random_uuid(); a1 uuid := gen_random_uuid();
BEGIN
  INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES(f1,'TEST-A','Synthetic Test A','active'),(f2,'TEST-B','Synthetic Test B','active');
  INSERT INTO patient.patient(id,facility_id,mrn,status) VALUES(p1,f1,'T-001','active');
  INSERT INTO platform.app_user(id,facility_id,username,display_name,status) VALUES(u1,f1,'synthetic.test','Synthetic Test User','active');
  BEGIN
    INSERT INTO patient.patient(facility_id,mrn,status) VALUES(f1,'T-001','active');
    RAISE EXCEPTION 'Expected duplicate MRN rejection';
  EXCEPTION WHEN unique_violation THEN NULL; END;
  BEGIN
    INSERT INTO encounter.encounter(facility_id,patient_id,encounter_no,encounter_type) VALUES(f2,p1,'E-001','OPD');
    RAISE EXCEPTION 'Expected cross-facility patient rejection';
  EXCEPTION WHEN foreign_key_violation THEN NULL; END;
  BEGIN
    INSERT INTO encounter.queue_entry(facility_id,ticket_id,service_code,status,entered_at,called_at,serving_at)
    VALUES(f1,gen_random_uuid(),'REG','serving',now(),now(),now()-interval '1 minute');
    RAISE EXCEPTION 'Expected invalid queue timestamps rejection';
  EXCEPTION WHEN foreign_key_violation OR check_violation THEN NULL; END;
  INSERT INTO encounter.encounter(id,facility_id,patient_id,encounter_no,encounter_type) VALUES(e1,f1,p1,'E-CLINICAL-001','DIAGNOSTIC');
  INSERT INTO clinical.diagnostic_order(id,facility_id,patient_id,encounter_id,order_no,service_code,ordered_by) VALUES(o1,f1,p1,e1,'D-TEST-001','XRAY',u1);
  INSERT INTO clinical.diagnostic_result(id,facility_id,order_id,patient_id,result_text,status,entered_by) VALUES(r1,f1,o1,p1,'Synthetic preliminary result','preliminary',u1);
  INSERT INTO clinical.result_attachment(id,facility_id,result_id,original_filename,media_type,byte_size,sha256,storage_key,uploaded_by) VALUES(a1,f1,r1,'synthetic.pdf','application/pdf',10,repeat('a',64),'synthetic/key',u1);
  BEGIN
    UPDATE clinical.result_attachment SET upload_status='available' WHERE id=a1;
    RAISE EXCEPTION 'Expected unscanned attachment release rejection';
  EXCEPTION WHEN check_violation THEN NULL; END;
  BEGIN
    INSERT INTO clinical.attachment_event(facility_id,attachment_id,event_type,new_status,actor_id,correlation_id) VALUES(f2,a1,'registered','awaiting_upload',u1,gen_random_uuid());
    RAISE EXCEPTION 'Expected cross-facility attachment event rejection';
  EXCEPTION WHEN foreign_key_violation THEN NULL; END;
END $$;
ROLLBACK;
SELECT 'AA ONE HIS database constraint tests passed' AS result;
