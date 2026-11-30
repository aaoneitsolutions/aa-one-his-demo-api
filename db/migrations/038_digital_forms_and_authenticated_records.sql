BEGIN;
CREATE SCHEMA IF NOT EXISTS records;
INSERT INTO platform.schema_migration(version,description) VALUES ('038','digital forms signatures and authenticated perioperative records') ON CONFLICT DO NOTHING;

ALTER TABLE patient.registration_profile ADD COLUMN IF NOT EXISTS suffix varchar(30), ADD COLUMN IF NOT EXISTS preferred_name varchar(120),
 ADD COLUMN IF NOT EXISTS civil_status varchar(30), ADD COLUMN IF NOT EXISTS nationality varchar(80), ADD COLUMN IF NOT EXISTS email varchar(254),
 ADD COLUMN IF NOT EXISTS language_preference varchar(80), ADD COLUMN IF NOT EXISTS religion varchar(120), ADD COLUMN IF NOT EXISTS accessibility_needs varchar(500),
 ADD COLUMN IF NOT EXISTS guardian_name varchar(240), ADD COLUMN IF NOT EXISTS guardian_relationship varchar(80), ADD COLUMN IF NOT EXISTS philhealth_no varchar(30),
 ADD COLUMN IF NOT EXISTS hmo_name varchar(160), ADD COLUMN IF NOT EXISTS hmo_member_no varchar(80), ADD COLUMN IF NOT EXISTS privacy_notice_acknowledged_at timestamptz;

CREATE TABLE records.form_template (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), code varchar(60) NOT NULL,
 title varchar(240) NOT NULL, category varchar(40) NOT NULL CHECK(category IN ('general_consent','privacy','sharing','admission','procedure','anesthesia','surgery','transfusion','diagnostic','telemedicine','release','financial','refusal')),
 active boolean NOT NULL DEFAULT true, UNIQUE(facility_id,code), UNIQUE(id,facility_id)
);
CREATE TABLE records.form_template_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL, template_id uuid NOT NULL, version_no integer NOT NULL CHECK(version_no>0),
 content_text text NOT NULL, content_sha256 char(64) NOT NULL CHECK(content_sha256 ~ '^[0-9a-f]{64}$'), effective_at timestamptz NOT NULL DEFAULT now(), retired_at timestamptz,
 created_by uuid, UNIQUE(template_id,version_no), UNIQUE(id,facility_id), FOREIGN KEY(template_id,facility_id) REFERENCES records.form_template(id,facility_id)
);
CREATE TABLE records.form_instance (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL, patient_id uuid NOT NULL, encounter_id uuid NOT NULL, template_version_id uuid NOT NULL,
 status varchar(30) NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','pending_signatures','signed','refused','revoked','emergency_exception')),
 signer_capacity varchar(30) NOT NULL CHECK(signer_capacity IN ('patient','guardian','authorized_representative','emergency_exception')),
 representative_name varchar(240), representative_relationship varchar(100), snapshot_content text NOT NULL, snapshot_sha256 char(64) NOT NULL CHECK(snapshot_sha256 ~ '^[0-9a-f]{64}$'),
 explanation_language varchar(80), explained_by uuid, finalized_at timestamptz, finalized_by uuid, reason text, created_at timestamptz NOT NULL DEFAULT now(), created_by uuid NOT NULL,
 UNIQUE(id,facility_id), FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id), FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
 FOREIGN KEY(template_version_id,facility_id) REFERENCES records.form_template_version(id,facility_id), CHECK(signer_capacity='patient' OR representative_name IS NOT NULL)
);
CREATE TABLE records.form_signature (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL, form_instance_id uuid NOT NULL, signer_role varchar(30) NOT NULL CHECK(signer_role IN ('patient','guardian','authorized_representative','witness','interpreter')),
 signer_name varchar(240) NOT NULL, signature_method varchar(30) NOT NULL CHECK(signature_method IN ('drawn','typed_attestation','thumb_mark','biometric_reference')),
 signature_data text NOT NULL, signature_sha256 char(64) NOT NULL CHECK(signature_sha256 ~ '^[0-9a-f]{64}$'), signed_at timestamptz NOT NULL DEFAULT now(), captured_by uuid NOT NULL,
 FOREIGN KEY(form_instance_id,facility_id) REFERENCES records.form_instance(id,facility_id)
);
CREATE TABLE records.form_event (
 id bigserial PRIMARY KEY, facility_id uuid NOT NULL, form_instance_id uuid NOT NULL, event_type varchar(40) NOT NULL,
 prior_status varchar(30), new_status varchar(30), reason text, actor_id uuid NOT NULL, occurred_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(form_instance_id,facility_id) REFERENCES records.form_instance(id,facility_id)
);
CREATE OR REPLACE FUNCTION records.protect_signed_form() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN IF OLD.status<>'draft' AND (NEW.snapshot_content<>OLD.snapshot_content OR NEW.snapshot_sha256<>OLD.snapshot_sha256 OR NEW.template_version_id<>OLD.template_version_id) THEN RAISE EXCEPTION 'Finalized form snapshot is immutable'; END IF; RETURN NEW; END $$;
CREATE TRIGGER tr_protect_signed_form BEFORE UPDATE ON records.form_instance FOR EACH ROW EXECUTE FUNCTION records.protect_signed_form();
CREATE OR REPLACE FUNCTION records.block_signature_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'Signature records are immutable'; END $$;
CREATE TRIGGER tr_signature_update BEFORE UPDATE OR DELETE ON records.form_signature FOR EACH ROW EXECUTE FUNCTION records.block_signature_mutation();

ALTER TABLE clinical.note ADD COLUMN IF NOT EXISTS author_role varchar(80), ADD COLUMN IF NOT EXISTS attestation text, ADD COLUMN IF NOT EXISTS signed_content_sha256 char(64);
ALTER TABLE clinical.note ADD CONSTRAINT ck_signed_note_digest CHECK(status<>'signed' OR (attestation IS NOT NULL AND signed_content_sha256 ~ '^[0-9a-f]{64}$'));

INSERT INTO platform.permission(code,resource,action) VALUES
 ('records.form.read','digital_form','read'),('records.form.create','digital_form','create'),('records.form.sign','digital_form','sign'),
 ('records.form.finalize','digital_form','finalize'),('records.form.revoke','digital_form','revoke') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform.role_permission(role_id,permission_id) SELECT r.id,p.id FROM platform.role r JOIN platform.permission p ON p.code LIKE 'records.form.%' WHERE r.code='SYNTHETIC_DEMO_ADMIN' ON CONFLICT DO NOTHING;
COMMIT;
