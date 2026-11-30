BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('010','versioned ICD-10 and RVS encounter coding') ON CONFLICT DO NOTHING;
ALTER TABLE master_data.code_system ADD COLUMN coding_scheme varchar(20) NOT NULL DEFAULT 'OTHER' CHECK(coding_scheme IN ('ICD10','RVS','OTHER'));
ALTER TABLE master_data.concept ADD CONSTRAINT uq_concept_code_version UNIQUE(id,code_version_id);

CREATE TABLE clinical.encounter_diagnosis (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 encounter_id uuid NOT NULL, concept_id uuid NOT NULL REFERENCES master_data.concept(id), code_version_id uuid NOT NULL REFERENCES master_data.code_version(id),
 code_snapshot varchar(80) NOT NULL, display_snapshot varchar(300) NOT NULL,
 diagnosis_type varchar(20) NOT NULL CHECK(diagnosis_type IN ('principal','secondary','provisional')),
 rank smallint NOT NULL DEFAULT 1 CHECK(rank BETWEEN 1 AND 99), status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','entered_in_error')),
 onset_date date, coded_by uuid NOT NULL, coded_at timestamptz NOT NULL DEFAULT now(), error_reason text,
 UNIQUE(id,facility_id), FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(concept_id,code_version_id) REFERENCES master_data.concept(id,code_version_id),
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id), FOREIGN KEY(coded_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 UNIQUE(encounter_id,concept_id,diagnosis_type,rank)
);
CREATE UNIQUE INDEX uq_principal_diagnosis ON clinical.encounter_diagnosis(encounter_id) WHERE diagnosis_type='principal' AND status='active';

CREATE TABLE clinical.encounter_procedure (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 encounter_id uuid NOT NULL, concept_id uuid NOT NULL REFERENCES master_data.concept(id), code_version_id uuid NOT NULL REFERENCES master_data.code_version(id),
 code_snapshot varchar(80) NOT NULL, display_snapshot varchar(300) NOT NULL, performed_at timestamptz NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','entered_in_error')), coded_by uuid NOT NULL,
 coded_at timestamptz NOT NULL DEFAULT now(), error_reason text, UNIQUE(id,facility_id),
 FOREIGN KEY(concept_id,code_version_id) REFERENCES master_data.concept(id,code_version_id),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id), FOREIGN KEY(coded_by,facility_id) REFERENCES platform.app_user(id,facility_id)
);

CREATE TABLE clinical.coding_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), encounter_id uuid NOT NULL,
 coding_type varchar(20) NOT NULL CHECK(coding_type IN ('diagnosis','procedure')), coding_record_id uuid NOT NULL,
 action varchar(30) NOT NULL CHECK(action IN ('added','entered_in_error')), actor_id uuid NOT NULL, reason text,
 occurred_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id), FOREIGN KEY(actor_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE INDEX ix_encounter_diagnosis ON clinical.encounter_diagnosis(facility_id,encounter_id,rank);
CREATE INDEX ix_encounter_procedure ON clinical.encounter_procedure(facility_id,encounter_id,performed_at);
CREATE INDEX ix_coding_event ON clinical.coding_event(facility_id,encounter_id,occurred_at);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('clinical.coding.read','clinical_coding','read'),('clinical.diagnosis.add','encounter_diagnosis','create'),
 ('clinical.procedure.add','encounter_procedure','create'),('clinical.coding.correct','clinical_coding','update') ON CONFLICT(code) DO NOTHING;
COMMIT;
