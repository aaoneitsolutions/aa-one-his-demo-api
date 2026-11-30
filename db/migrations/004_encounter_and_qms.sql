BEGIN;
CREATE SCHEMA IF NOT EXISTS encounter;
INSERT INTO platform.schema_migration(version,description) VALUES ('004','encounter appointment and QMS') ON CONFLICT DO NOTHING;
CREATE TABLE encounter.appointment (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 service_item_id uuid NOT NULL, starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'booked' CHECK(status IN ('booked','confirmed','arrived','completed','cancelled','no_show')),
 created_at timestamptz NOT NULL DEFAULT now(), row_version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id), FOREIGN KEY(service_item_id,facility_id) REFERENCES master_data.service_item(id,facility_id),
 CHECK(ends_at > starts_at)
);
CREATE TABLE encounter.encounter (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), patient_id uuid NOT NULL,
 encounter_no varchar(40) NOT NULL, encounter_type varchar(30) NOT NULL CHECK(encounter_type IN ('OPD','ER','INPATIENT','DIAGNOSTIC','OTHER')),
 started_at timestamptz NOT NULL DEFAULT now(), ended_at timestamptz,
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('planned','active','on_hold','completed','cancelled','entered_in_error')),
 created_at timestamptz NOT NULL DEFAULT now(), row_version bigint NOT NULL DEFAULT 1,
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id), UNIQUE(facility_id,encounter_no), UNIQUE(id,facility_id),
 CHECK(ended_at IS NULL OR ended_at >= started_at)
);
CREATE INDEX ix_encounter_patient_time ON encounter.encounter(patient_id,started_at DESC);
CREATE TABLE encounter.care_team (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), encounter_id uuid NOT NULL,
 user_id uuid NOT NULL, role_code varchar(60) NOT NULL, starts_at timestamptz NOT NULL DEFAULT now(), ends_at timestamptz,
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id), FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK(ends_at IS NULL OR ends_at > starts_at)
);
CREATE TABLE encounter.queue_ticket (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
 public_token varchar(20) NOT NULL, service_date date NOT NULL DEFAULT current_date, issued_at timestamptz NOT NULL DEFAULT now(),
 patient_id uuid, encounter_id uuid, priority_code varchar(30) NOT NULL DEFAULT 'ordinary',
 status varchar(20) NOT NULL DEFAULT 'issued' CHECK(status IN ('issued','waiting','called','serving','held','transferred','completed','no_show','cancelled')),
 FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id), FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
 UNIQUE(facility_id,service_date,public_token)
);
CREATE TABLE encounter.queue_entry (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), ticket_id uuid NOT NULL REFERENCES encounter.queue_ticket(id),
 service_code varchar(40) NOT NULL, counter_location_id uuid, priority smallint NOT NULL DEFAULT 100,
 entered_at timestamptz NOT NULL DEFAULT now(), called_at timestamptz, serving_at timestamptz, completed_at timestamptz,
 status varchar(20) NOT NULL DEFAULT 'waiting' CHECK(status IN ('waiting','called','serving','held','transferred','completed','no_show','cancelled')),
 FOREIGN KEY(counter_location_id,facility_id) REFERENCES platform.location(id,facility_id), CHECK(priority BETWEEN 0 AND 1000),
 CHECK(called_at IS NULL OR called_at >= entered_at), CHECK(serving_at IS NULL OR (called_at IS NOT NULL AND serving_at >= called_at)),
 CHECK(completed_at IS NULL OR (serving_at IS NOT NULL AND completed_at >= serving_at))
);
CREATE INDEX ix_queue_waiting ON encounter.queue_entry(facility_id,service_code,priority,entered_at) WHERE status='waiting';
COMMIT;

