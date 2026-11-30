BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('048','synthetic final SOA snapshots for demonstration journeys') ON CONFLICT DO NOTHING;
DO $$
DECLARE f uuid; u uuid; p1 uuid; p2 uuid; e1 uuid; e2 uuid; s1 uuid; s2 uuid;
BEGIN
 SELECT id INTO f FROM platform.facility WHERE facility_code='DEMO-QZ' LIMIT 1;
 SELECT id INTO u FROM platform.app_user WHERE facility_id=f AND username='demo.admin' LIMIT 1;
 SELECT id INTO p1 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-OPD-0001';
 SELECT id INTO p2 FROM patient.patient WHERE facility_id=f AND mrn='DEMO-IPD-0001';
 SELECT id INTO e1 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-OPD-2026-0001';
 SELECT id INTO e2 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-IPD-2026-0001';
 IF f IS NULL OR u IS NULL OR p1 IS NULL OR p2 IS NULL OR e1 IS NULL OR e2 IS NULL THEN RAISE EXCEPTION 'Synthetic journey records are not ready'; END IF;
 INSERT INTO billing.soa_snapshot(facility_id,patient_id,encounter_id,soa_reference,version,status,patient_snapshot,encounter_snapshot,clinical_snapshot,gross_amount,philhealth_amount,patient_amount,paid_amount,balance_due,finalized_by,finalized_at,created_by)
 SELECT f,p1,e1,'DEMO-SOA-OPD-0001',1,'final',jsonb_build_object('name','Maria Luz Santos','mrn','DEMO-OPD-0001','address','Synthetic address, Quezon'),jsonb_build_object('number','DEMO-OPD-2026-0001','type','OPD','startedAt','2026-11-30T08:30:00+08:00','endedAt','2026-11-30T10:00:00+08:00'),jsonb_build_object('diagnoses',jsonb_build_array(jsonb_build_object('code','J06.9','display','Acute upper respiratory infection, unspecified'))),1350,500,850,350,500,u,'2026-11-30 10:05+08',u
 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_snapshot WHERE facility_id=f AND soa_reference='DEMO-SOA-OPD-0001');
 SELECT id INTO s1 FROM billing.soa_snapshot WHERE facility_id=f AND soa_reference='DEMO-SOA-OPD-0001';
 INSERT INTO billing.soa_line_snapshot(facility_id,soa_id,section,category_code,description,gross_amount,philhealth_amount,patient_amount,display_order)
 SELECT f,s1,'HCI','OPD-CONSULT','General medicine consultation',800,300,500,1 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_line_snapshot WHERE soa_id=s1);
 INSERT INTO billing.soa_line_snapshot(facility_id,soa_id,section,category_code,description,gross_amount,philhealth_amount,patient_amount,display_order)
 SELECT f,s1,'HCI','CBC','Complete blood count',550,200,350,2 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_line_snapshot WHERE soa_id=s1 AND category_code='CBC');
 INSERT INTO billing.soa_snapshot(facility_id,patient_id,encounter_id,soa_reference,version,status,patient_snapshot,encounter_snapshot,clinical_snapshot,gross_amount,philhealth_amount,patient_amount,paid_amount,balance_due,finalized_by,finalized_at,created_by)
 SELECT f,p2,e2,'DEMO-SOA-IPD-0001',1,'final',jsonb_build_object('name','Daniel Reyes Cruz','mrn','DEMO-IPD-0001','address','Synthetic address, Quezon'),jsonb_build_object('number','DEMO-IPD-2026-0001','type','INPATIENT','room','DEMO-201','startedAt','2026-11-26T14:00:00+08:00','endedAt','2026-11-30T11:00:00+08:00'),jsonb_build_object('diagnoses',jsonb_build_array(jsonb_build_object('code','K35.80','display','Acute appendicitis, unspecified')),'procedures',jsonb_build_array(jsonb_build_object('code','44625','display','Appendectomy procedure'))),81000,44625,36375,15000,21375,u,'2026-11-30 11:15+08',u
 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_snapshot WHERE facility_id=f AND soa_reference='DEMO-SOA-IPD-0001');
 SELECT id INTO s2 FROM billing.soa_snapshot WHERE facility_id=f AND soa_reference='DEMO-SOA-IPD-0001';
 INSERT INTO billing.soa_line_snapshot(facility_id,soa_id,section,category_code,description,gross_amount,philhealth_amount,patient_amount,display_order)
 SELECT f,s2,'HCI','ROOM-PRIVATE','Private room accommodation (4 days)',16000,8000,8000,1 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_line_snapshot WHERE soa_id=s2);
 INSERT INTO billing.soa_line_snapshot(facility_id,soa_id,section,category_code,description,gross_amount,philhealth_amount,patient_amount,display_order)
 SELECT f,s2,'HCI','OR-APP','Operating room and appendectomy service',65000,36625,28375,2 WHERE NOT EXISTS (SELECT 1 FROM billing.soa_line_snapshot WHERE soa_id=s2 AND category_code='OR-APP');
END $$;
COMMIT;
