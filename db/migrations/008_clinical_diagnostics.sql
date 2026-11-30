BEGIN;
CREATE SCHEMA IF NOT EXISTS clinical;
INSERT INTO platform.schema_migration(version,description) VALUES ('008','clinical notes and manual diagnostic workflows') ON CONFLICT DO NOTHING;

CREATE TABLE clinical.note (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 encounter_id uuid NOT NULL, note_type varchar(40) NOT NULL, title varchar(160) NOT NULL, content_text text NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','signed','entered_in_error')),
 authored_by uuid NOT NULL, authored_at timestamptz NOT NULL DEFAULT now(), signed_by uuid, signed_at timestamptz,
 row_version bigint NOT NULL DEFAULT 1, UNIQUE(id,facility_id),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
 FOREIGN KEY(authored_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(signed_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK((status='signed')=(signed_by IS NOT NULL AND signed_at IS NOT NULL))
);
CREATE INDEX ix_clinical_note_encounter ON clinical.note(facility_id,encounter_id,authored_at DESC);
CREATE OR REPLACE FUNCTION clinical.protect_signed_note() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF OLD.status='signed' AND (NEW.content_text IS DISTINCT FROM OLD.content_text OR NEW.title IS DISTINCT FROM OLD.title OR NEW.note_type IS DISTINCT FROM OLD.note_type) THEN
  RAISE EXCEPTION 'signed clinical note content is immutable';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_protect_signed_note BEFORE UPDATE ON clinical.note FOR EACH ROW EXECUTE FUNCTION clinical.protect_signed_note();

CREATE TABLE clinical.diagnostic_order (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 encounter_id uuid NOT NULL, order_no varchar(40) NOT NULL, service_code varchar(40) NOT NULL, priority varchar(20) NOT NULL DEFAULT 'routine',
 clinical_indication text, status varchar(20) NOT NULL DEFAULT 'ordered' CHECK(status IN ('ordered','in_progress','completed','cancelled')),
 ordered_by uuid NOT NULL, ordered_at timestamptz NOT NULL DEFAULT now(), row_version bigint NOT NULL DEFAULT 1,
 UNIQUE(facility_id,order_no), UNIQUE(id,facility_id),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
 FOREIGN KEY(ordered_by,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE INDEX ix_diagnostic_order_encounter ON clinical.diagnostic_order(facility_id,encounter_id,ordered_at DESC);

CREATE TABLE clinical.diagnostic_result (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), order_id uuid NOT NULL,
 patient_id uuid NOT NULL, result_text text NOT NULL, interpretation text, status varchar(20) NOT NULL CHECK(status IN ('preliminary','final','corrected')),
 provenance varchar(20) NOT NULL DEFAULT 'manual' CHECK(provenance='manual'), entered_by uuid NOT NULL, entered_at timestamptz NOT NULL DEFAULT now(),
 verified_by uuid, verified_at timestamptz, correction_reason text, row_version bigint NOT NULL DEFAULT 1,
 UNIQUE(id,facility_id), FOREIGN KEY(order_id,facility_id) REFERENCES clinical.diagnostic_order(id,facility_id),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(entered_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(verified_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK(status!='final' OR (verified_by IS NOT NULL AND verified_at IS NOT NULL)),
 CHECK(status!='corrected' OR correction_reason IS NOT NULL)
);

CREATE TABLE clinical.result_attachment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), result_id uuid NOT NULL,
 original_filename varchar(255) NOT NULL, media_type varchar(100) NOT NULL, byte_size bigint NOT NULL CHECK(byte_size BETWEEN 1 AND 26214400),
 sha256 char(64) NOT NULL CHECK(sha256 ~ '^[0-9a-f]{64}$'), storage_key varchar(500) NOT NULL,
 scan_status varchar(20) NOT NULL DEFAULT 'pending' CHECK(scan_status IN ('pending','clean','rejected')),
 uploaded_by uuid NOT NULL, uploaded_at timestamptz NOT NULL DEFAULT now(), UNIQUE(facility_id,storage_key),
 FOREIGN KEY(result_id,facility_id) REFERENCES clinical.diagnostic_result(id,facility_id),
 FOREIGN KEY(uploaded_by,facility_id) REFERENCES platform.app_user(id,facility_id)
);

INSERT INTO platform.permission(code,resource,action) VALUES
 ('clinical.note.create','clinical_note','create'),('clinical.note.sign','clinical_note','sign'),
 ('diagnostic.order.create','diagnostic_order','create'),('diagnostic.result.enter','diagnostic_result','create'),
 ('diagnostic.attachment.register','result_attachment','create') ON CONFLICT(code) DO NOTHING;
COMMIT;
