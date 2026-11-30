BEGIN;
CREATE SCHEMA IF NOT EXISTS inpatient;
INSERT INTO platform.schema_migration(version,description) VALUES ('011','inpatient admission bed transfer and discharge') ON CONFLICT DO NOTHING;
CREATE TABLE inpatient.ward (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),code varchar(30) NOT NULL,name varchar(150) NOT NULL,
 ward_type varchar(30) NOT NULL DEFAULT 'general',status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),UNIQUE(facility_id,code),UNIQUE(id,facility_id)
);
CREATE TABLE inpatient.room (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),ward_id uuid NOT NULL,code varchar(30) NOT NULL,
 accommodation_class varchar(30) NOT NULL,isolation_capable boolean NOT NULL DEFAULT false,status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),
 FOREIGN KEY(ward_id,facility_id) REFERENCES inpatient.ward(id,facility_id),UNIQUE(facility_id,ward_id,code),UNIQUE(id,facility_id)
);
CREATE TABLE inpatient.bed (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),room_id uuid NOT NULL,code varchar(30) NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'available' CHECK(status IN ('available','occupied','reserved','cleaning','maintenance','inactive')),
 FOREIGN KEY(room_id,facility_id) REFERENCES inpatient.room(id,facility_id),UNIQUE(facility_id,room_id,code),UNIQUE(id,facility_id)
);
CREATE TABLE inpatient.admission (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),patient_id uuid NOT NULL,encounter_id uuid NOT NULL,
 admission_no varchar(40) NOT NULL,admitted_at timestamptz NOT NULL DEFAULT now(),discharged_at timestamptz,
 admission_type varchar(30) NOT NULL CHECK(admission_type IN ('elective','emergency','transfer')),
 status varchar(20) NOT NULL DEFAULT 'admitted' CHECK(status IN ('admitted','discharged','cancelled')),attending_user_id uuid NOT NULL,row_version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
 FOREIGN KEY(attending_user_id,facility_id) REFERENCES platform.app_user(id,facility_id),UNIQUE(facility_id,admission_no),UNIQUE(encounter_id),UNIQUE(id,facility_id),
 CHECK(discharged_at IS NULL OR discharged_at>=admitted_at)
);
CREATE TABLE inpatient.bed_assignment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),admission_id uuid NOT NULL,bed_id uuid NOT NULL,
 assignment_type varchar(20) NOT NULL CHECK(assignment_type IN ('admission','transfer')),started_at timestamptz NOT NULL DEFAULT now(),ended_at timestamptz,
 assigned_by uuid NOT NULL,ended_by uuid,transfer_reason text,
 FOREIGN KEY(admission_id,facility_id) REFERENCES inpatient.admission(id,facility_id),FOREIGN KEY(bed_id,facility_id) REFERENCES inpatient.bed(id,facility_id),
 FOREIGN KEY(assigned_by,facility_id) REFERENCES platform.app_user(id,facility_id),FOREIGN KEY(ended_by,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(ended_at IS NULL OR ended_at>=started_at)
);
CREATE UNIQUE INDEX uq_active_bed_assignment ON inpatient.bed_assignment(bed_id) WHERE ended_at IS NULL;
CREATE UNIQUE INDEX uq_active_admission_bed ON inpatient.bed_assignment(admission_id) WHERE ended_at IS NULL;
CREATE TABLE inpatient.discharge_summary (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),admission_id uuid NOT NULL,
 hospital_course text NOT NULL,discharge_condition text NOT NULL,follow_up_plan text NOT NULL,status varchar(20) NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','signed','entered_in_error')),
 authored_by uuid NOT NULL,authored_at timestamptz NOT NULL DEFAULT now(),signed_by uuid,signed_at timestamptz,row_version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(admission_id,facility_id) REFERENCES inpatient.admission(id,facility_id),FOREIGN KEY(authored_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(signed_by,facility_id) REFERENCES platform.app_user(id,facility_id),UNIQUE(admission_id),UNIQUE(id,facility_id),CHECK((status='signed')=(signed_by IS NOT NULL AND signed_at IS NOT NULL))
);
CREATE OR REPLACE FUNCTION inpatient.protect_signed_summary() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN IF OLD.status='signed' AND (NEW.hospital_course IS DISTINCT FROM OLD.hospital_course OR NEW.discharge_condition IS DISTINCT FROM OLD.discharge_condition OR NEW.follow_up_plan IS DISTINCT FROM OLD.follow_up_plan) THEN RAISE EXCEPTION 'signed discharge summary is immutable';END IF;RETURN NEW;END $$;
CREATE TRIGGER trg_protect_signed_summary BEFORE UPDATE ON inpatient.discharge_summary FOR EACH ROW EXECUTE FUNCTION inpatient.protect_signed_summary();
CREATE TABLE inpatient.inpatient_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),admission_id uuid NOT NULL,event_type varchar(30) NOT NULL,
 details jsonb NOT NULL DEFAULT '{}'::jsonb,actor_id uuid NOT NULL,occurred_at timestamptz NOT NULL DEFAULT now(),correlation_id uuid NOT NULL,
 FOREIGN KEY(admission_id,facility_id) REFERENCES inpatient.admission(id,facility_id),FOREIGN KEY(actor_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE INDEX ix_bed_status ON inpatient.bed(facility_id,status);CREATE INDEX ix_admission_patient ON inpatient.admission(facility_id,patient_id,admitted_at DESC);
INSERT INTO platform.permission(code,resource,action) VALUES
('inpatient.admit','admission','create'),('inpatient.bed.assign','bed_assignment','create'),('inpatient.bed.read','bed','read'),
('inpatient.summary.create','discharge_summary','create'),('inpatient.summary.sign','discharge_summary','sign'),('inpatient.discharge','admission','discharge') ON CONFLICT(code) DO NOTHING;
COMMIT;
