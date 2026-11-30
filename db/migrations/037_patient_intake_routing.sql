BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('037','patient registration profile and intake routing') ON CONFLICT DO NOTHING;
CREATE TABLE patient.registration_profile (
 patient_id uuid PRIMARY KEY REFERENCES patient.patient(id), facility_id uuid NOT NULL,
 mobile varchar(30), address_text varchar(500), emergency_contact varchar(240), updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id)
);
CREATE TABLE encounter.intake_detail (
 encounter_id uuid PRIMARY KEY, facility_id uuid NOT NULL, destination_code varchar(40) NOT NULL
  CHECK(destination_code IN ('OPD_CLINIC','EMERGENCY','INPATIENT_ADMISSION','EXTERNAL_DIAGNOSTIC')),
 visit_reason varchar(1000) NOT NULL, provider_display varchar(240), referral_source_type varchar(40)
  CHECK(referral_source_type IS NULL OR referral_source_type IN ('clinic','hospital','doctor','self')),
 referrer_name varchar(240), external_request_no varchar(100), service_codes text[] NOT NULL DEFAULT '{}',
 created_by uuid NOT NULL, created_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id)
);
CREATE INDEX ix_intake_destination_time ON encounter.intake_detail(facility_id,destination_code,created_at DESC);
COMMIT;
