BEGIN;
CREATE SCHEMA IF NOT EXISTS patient;
INSERT INTO platform.schema_migration(version,description) VALUES ('003','patient identity') ON CONFLICT DO NOTHING;
CREATE TABLE patient.patient (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), mrn varchar(40) NOT NULL,
 birth_date date, sex_at_birth varchar(20) CHECK(sex_at_birth IN ('female','male','intersex','unknown','not_recorded')),
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','merged','inactive','deceased')),
 merged_into_id uuid REFERENCES patient.patient(id), deceased_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 created_by uuid, row_version bigint NOT NULL DEFAULT 1 CHECK(row_version > 0), UNIQUE(facility_id,mrn), UNIQUE(id,facility_id),
 CHECK((status='merged' AND merged_into_id IS NOT NULL) OR (status<>'merged' AND merged_into_id IS NULL)), CHECK(merged_into_id IS NULL OR merged_into_id <> id)
);
CREATE TABLE patient.patient_name (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), patient_id uuid NOT NULL REFERENCES patient.patient(id), name_use varchar(20) NOT NULL DEFAULT 'official',
 family varchar(120) NOT NULL, given varchar(120) NOT NULL, middle varchar(120), suffix varchar(30), valid_from date NOT NULL DEFAULT current_date, valid_to date,
 created_at timestamptz NOT NULL DEFAULT now(), CHECK(valid_to IS NULL OR valid_to >= valid_from)
);
CREATE INDEX ix_patient_name_search ON patient.patient_name(lower(family),lower(given));
CREATE TABLE patient.patient_identifier (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), patient_id uuid NOT NULL REFERENCES patient.patient(id), identifier_type varchar(50) NOT NULL,
 value varchar(160) NOT NULL, issuer varchar(160) NOT NULL, status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive','entered_in_error')),
 created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(identifier_type,issuer,value)
);
CREATE TABLE patient.representative (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), patient_id uuid NOT NULL REFERENCES patient.patient(id), person_name varchar(240) NOT NULL,
 relationship varchar(80) NOT NULL, authority_type varchar(80) NOT NULL, valid_from timestamptz NOT NULL DEFAULT now(), valid_to timestamptz,
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','expired','revoked')), CHECK(valid_to IS NULL OR valid_to > valid_from)
);
CREATE TABLE patient.duplicate_case (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_a_id uuid NOT NULL,
 patient_b_id uuid NOT NULL, score numeric(5,4) NOT NULL CHECK(score BETWEEN 0 AND 1),
 status varchar(20) NOT NULL DEFAULT 'open' CHECK(status IN ('open','confirmed_duplicate','not_duplicate','merged','dismissed')),
 resolution text, created_at timestamptz NOT NULL DEFAULT now(), resolved_at timestamptz,
 FOREIGN KEY(patient_a_id,facility_id) REFERENCES patient.patient(id,facility_id), FOREIGN KEY(patient_b_id,facility_id) REFERENCES patient.patient(id,facility_id),
 CHECK(patient_a_id <> patient_b_id), UNIQUE(facility_id,patient_a_id,patient_b_id)
);
CREATE TABLE patient.merge_history (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), surviving_patient_id uuid NOT NULL,
 source_patient_id uuid NOT NULL, reason text NOT NULL, merged_at timestamptz NOT NULL DEFAULT now(), merged_by uuid NOT NULL,
 reversed_at timestamptz, reversed_by uuid, reversal_reason text,
 FOREIGN KEY(surviving_patient_id,facility_id) REFERENCES patient.patient(id,facility_id), FOREIGN KEY(source_patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 CHECK(surviving_patient_id <> source_patient_id), CHECK((reversed_at IS NULL AND reversed_by IS NULL) OR (reversed_at IS NOT NULL AND reversed_by IS NOT NULL AND reversal_reason IS NOT NULL))
);
COMMIT;

