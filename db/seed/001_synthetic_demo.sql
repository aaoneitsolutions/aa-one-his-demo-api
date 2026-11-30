BEGIN;
INSERT INTO platform.facility(id,facility_code,legal_name,status) VALUES ('10000000-0000-4000-8000-000000000001','DEMO-QZ','AA ONE Synthetic General Hospital','active') ON CONFLICT DO NOTHING;
INSERT INTO platform.department(id,facility_id,code,name,clinical_flag) VALUES
('11000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','REG','Registration',false),
('11000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000001','OPD','Outpatient Department',true) ON CONFLICT DO NOTHING;
INSERT INTO platform.location(id,facility_id,department_id,location_type,code,name) VALUES
('12000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','11000000-0000-4000-8000-000000000001','counter','REG-01','Registration Counter 1') ON CONFLICT DO NOTHING;
INSERT INTO master_data.unit(id,code,display) VALUES ('20000000-0000-4000-8000-000000000001','EA','Each') ON CONFLICT DO NOTHING;
INSERT INTO master_data.service_item(id,facility_id,code,name,service_type) VALUES
('21000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','OPD-GEN','General OPD Consultation','consultation') ON CONFLICT DO NOTHING;
INSERT INTO patient.patient(id,facility_id,mrn,birth_date,sex_at_birth,created_by) VALUES
('30000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','DEMO-000001','1990-01-15','female',NULL) ON CONFLICT DO NOTHING;
INSERT INTO patient.patient_name(id,patient_id,family,given,middle) VALUES
('31000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000001','Santos','Maria','Demo') ON CONFLICT DO NOTHING;
INSERT INTO encounter.queue_ticket(id,facility_id,public_token,service_date,status) VALUES
('40000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','REG-001',current_date,'waiting') ON CONFLICT DO NOTHING;
INSERT INTO encounter.queue_entry(id,facility_id,ticket_id,service_code,status) VALUES
('41000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','REG','waiting') ON CONFLICT DO NOTHING;
COMMIT;

