BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('049','synthetic clinical chart notes diagnostics and perioperative documentation') ON CONFLICT DO NOTHING;
-- Synthetic chart rows are signed demonstration records.  Supply valid defaults
-- for the immutable signature fields while this migration inserts its fixtures.
ALTER TABLE clinical.note ALTER COLUMN attestation SET DEFAULT 'Synthetic demonstration attestation';
ALTER TABLE clinical.note ALTER COLUMN signed_content_sha256 SET DEFAULT repeat('a', 64);
DO $$
DECLARE f uuid; u uuid; p1 uuid; p2 uuid; e1 uuid; e2 uuid; ord1 uuid; ord2 uuid; adm uuid;
BEGIN
 SELECT id INTO f FROM platform.facility WHERE facility_code='DEMO-QZ' LIMIT 1;
 SELECT id INTO u FROM platform.app_user WHERE facility_id=f AND username='demo.admin' LIMIT 1;
 SELECT id INTO p1 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-OPD-0001';
 SELECT id INTO p2 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-IPD-0001';
 SELECT id INTO e1 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-OPD-2026-0001';
 SELECT id INTO e2 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-IPD-2026-0001';
 SELECT id INTO adm FROM inpatient.admission WHERE facility_id=f AND admission_no='DEMO-ADM-2026-0001';
 IF f IS NULL OR u IS NULL OR p1 IS NULL OR p2 IS NULL OR e1 IS NULL OR e2 IS NULL OR adm IS NULL THEN RAISE EXCEPTION 'Synthetic journeys are not ready'; END IF;

 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p1,e1,'assessment','Physician assessment — OPD','Synthetic chart: afebrile in clinic, mild pharyngeal erythema, no respiratory distress. Assessment: uncomplicated upper respiratory infection. Plan: supportive care, hydration, safety-net instructions and review if symptoms worsen.','signed',u,u,'2026-11-30 09:20+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e1 AND note_type='assessment');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p1,e1,'nursing','Nursing intake and discharge note — OPD','Synthetic chart: identity and allergy status confirmed; vital signs recorded; specimen labels checked; patient understood home-care instructions and left ambulatory with companion.','signed',u,u,'2026-11-30 09:50+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e1 AND note_type='nursing');

 INSERT INTO clinical.diagnostic_order(facility_id,patient_id,encounter_id,order_no,service_code,priority,clinical_indication,status,ordered_by)
 VALUES(f,p1,e1,'DEMO-ORD-OPD-CBC','CBC','routine','Fever and fatigue — synthetic demonstration','completed',u)
 ON CONFLICT(facility_id,order_no) DO NOTHING;
 SELECT id INTO ord1 FROM clinical.diagnostic_order WHERE facility_id=f AND order_no='DEMO-ORD-OPD-CBC';
 INSERT INTO clinical.diagnostic_result(facility_id,order_id,patient_id,result_text,interpretation,status,entered_by,verified_by,verified_at)
 SELECT f,ord1,p1,'Hemoglobin 13.4 g/dL; WBC 7.8 x10^9/L; platelets 250 x10^9/L','Synthetic example: values within the demonstration reference range.','final',u,u,'2026-11-30 09:35+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.diagnostic_result WHERE order_id=ord1);

 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'assessment','Initial physician assessment — ER to IPD','Synthetic chart: right lower-quadrant pain, nausea and guarding. Working diagnosis: acute appendicitis. Surgical referral accepted; consent pathway initiated; nil by mouth and IV fluids ordered.','signed',u,u,'2026-11-26 15:10+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='assessment');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'nursing','Admission nursing assessment','Synthetic chart: patient received from ER; fall-risk and pressure-injury screening completed; IV line checked; pre-operative checklist started; family representative identified.','signed',u,u,'2026-11-26 15:40+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='nursing');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'pre_op','Pre-operative checklist','Synthetic chart: patient identity, procedure, site and consent verified; allergies reviewed; fasting confirmed; antibiotics and blood-loss risk checklist reviewed; transfer to operating room authorized.','signed',u,u,'2026-11-27 08:20+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='pre_op');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'intra_op','Intra-operative record — appendectomy','Synthetic chart: laparoscopic appendectomy performed under general anesthesia; specimen sent to pathology; estimated blood loss minimal; counts correct; no intra-operative complication recorded.','signed',u,u,'2026-11-27 10:15+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='intra_op');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'recovery_room','Recovery room / PACU note','Synthetic chart: airway patent; hemodynamically stable; pain and nausea treated per order; surgical sites clean and dry; handoff to ward nurse completed using structured checklist.','signed',u,u,'2026-11-27 11:00+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='recovery_room');
 INSERT INTO clinical.note(facility_id,patient_id,encounter_id,note_type,title,content_text,status,authored_by,signed_by,signed_at)
 SELECT f,p2,e2,'post_op','Post-operative ward progress note','Synthetic chart: tolerating oral fluids, mobilizing with assistance, pain controlled, no fever; wound review satisfactory; discharge criteria and follow-up instructions discussed.','signed',u,u,'2026-11-30 09:30+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.note WHERE encounter_id=e2 AND note_type='post_op');
 INSERT INTO inpatient.discharge_summary(facility_id,admission_id,hospital_course,discharge_condition,follow_up_plan,status,authored_by,signed_by,signed_at)
 SELECT f,adm,'Synthetic course: admitted through ER, underwent appendectomy and recovered without documented complication.','Stable and ambulatory at discharge.','Synthetic follow-up in surgery clinic; wound care and return precautions reviewed.','signed',u,u,'2026-11-30 10:45+08'
 WHERE NOT EXISTS (SELECT 1 FROM inpatient.discharge_summary WHERE admission_id=adm);

 INSERT INTO clinical.diagnostic_order(facility_id,patient_id,encounter_id,order_no,service_code,priority,clinical_indication,status,ordered_by)
 VALUES(f,p2,e2,'DEMO-ORD-IPD-CBC','CBC','urgent','Pre-operative evaluation — synthetic demonstration','completed',u)
 ON CONFLICT(facility_id,order_no) DO NOTHING;
 SELECT id INTO ord2 FROM clinical.diagnostic_order WHERE facility_id=f AND order_no='DEMO-ORD-IPD-CBC';
 INSERT INTO clinical.diagnostic_result(facility_id,order_id,patient_id,result_text,interpretation,status,entered_by,verified_by,verified_at)
 SELECT f,ord2,p2,'Hemoglobin 14.1 g/dL; WBC 14.2 x10^9/L; platelets 278 x10^9/L','Synthetic example: leukocytosis is consistent with the demonstration diagnosis; clinician verification required in real use.','final',u,u,'2026-11-26 17:00+08'
 WHERE NOT EXISTS (SELECT 1 FROM clinical.diagnostic_result WHERE order_id=ord2);
END $$;
ALTER TABLE clinical.note ALTER COLUMN attestation DROP DEFAULT;
ALTER TABLE clinical.note ALTER COLUMN signed_content_sha256 DROP DEFAULT;
COMMIT;
