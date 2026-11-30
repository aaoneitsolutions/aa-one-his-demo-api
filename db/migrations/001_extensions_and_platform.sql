BEGIN;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;
CREATE SCHEMA IF NOT EXISTS platform;
CREATE TABLE IF NOT EXISTS platform.schema_migration (
  version varchar(20) PRIMARY KEY,
  description text NOT NULL,
  applied_at timestamptz NOT NULL DEFAULT now(),
  checksum_sha256 char(64)
);
INSERT INTO platform.schema_migration(version,description) VALUES ('001','extensions and platform') ON CONFLICT DO NOTHING;

CREATE TABLE platform.facility (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_code varchar(30) NOT NULL UNIQUE,
  legal_name varchar(200) NOT NULL,
  time_zone varchar(64) NOT NULL DEFAULT 'Asia/Manila',
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','active','suspended','retired')),
  created_at timestamptz NOT NULL DEFAULT now(),
  row_version bigint NOT NULL DEFAULT 1 CHECK (row_version > 0)
);
CREATE TABLE platform.department (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
  code varchar(30) NOT NULL, name varchar(150) NOT NULL, clinical_flag boolean NOT NULL DEFAULT false,
  status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),
  created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(facility_id,code), UNIQUE(id,facility_id)
);
CREATE TABLE platform.location (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
  department_id uuid, location_type varchar(30) NOT NULL, code varchar(30) NOT NULL, name varchar(150) NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),
  created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(facility_id,code), UNIQUE(id,facility_id),
  FOREIGN KEY(department_id,facility_id) REFERENCES platform.department(id,facility_id)
);
CREATE TABLE platform.app_user (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
  username citext NOT NULL, display_name varchar(200) NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'invited' CHECK(status IN ('invited','active','locked','disabled')),
  professional_id varchar(100), created_at timestamptz NOT NULL DEFAULT now(), row_version bigint NOT NULL DEFAULT 1,
  UNIQUE(facility_id,username), UNIQUE(id,facility_id)
);
CREATE TABLE platform.role (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid REFERENCES platform.facility(id),
  code varchar(80) NOT NULL, name varchar(150) NOT NULL, status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),
  UNIQUE(facility_id,code)
);
CREATE TABLE platform.permission (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(120) NOT NULL UNIQUE, resource varchar(80) NOT NULL, action varchar(50) NOT NULL);
CREATE TABLE platform.role_permission (role_id uuid NOT NULL REFERENCES platform.role(id), permission_id uuid NOT NULL REFERENCES platform.permission(id), PRIMARY KEY(role_id,permission_id));
CREATE TABLE platform.user_role (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
  user_id uuid NOT NULL, role_id uuid NOT NULL REFERENCES platform.role(id), starts_at timestamptz NOT NULL DEFAULT now(), ends_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(), CHECK(ends_at IS NULL OR ends_at > starts_at),
  FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE TABLE platform.number_sequence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
  sequence_type varchar(40) NOT NULL, prefix varchar(20) NOT NULL DEFAULT '', period_key varchar(20) NOT NULL DEFAULT 'GLOBAL',
  next_value bigint NOT NULL DEFAULT 1 CHECK(next_value > 0), UNIQUE(facility_id,sequence_type,period_key)
);
CREATE TABLE platform.audit_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid REFERENCES platform.facility(id), occurred_at timestamptz NOT NULL DEFAULT now(),
  actor_id uuid, action varchar(100) NOT NULL, resource_type varchar(100) NOT NULL, resource_id uuid, patient_id uuid,
  purpose varchar(100), outcome varchar(20) NOT NULL CHECK(outcome IN ('success','denied','failure')),
  correlation_id uuid NOT NULL, details_json jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX ix_audit_facility_time ON platform.audit_event(facility_id,occurred_at DESC);
CREATE INDEX ix_audit_patient_time ON platform.audit_event(patient_id,occurred_at DESC) WHERE patient_id IS NOT NULL;
CREATE TABLE platform.outbox_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid REFERENCES platform.facility(id), aggregate_type varchar(100) NOT NULL,
  aggregate_id uuid NOT NULL, event_type varchar(150) NOT NULL, schema_version integer NOT NULL DEFAULT 1,
  payload jsonb NOT NULL, occurred_at timestamptz NOT NULL DEFAULT now(), published_at timestamptz, attempts integer NOT NULL DEFAULT 0
);
CREATE INDEX ix_outbox_unpublished ON platform.outbox_event(occurred_at) WHERE published_at IS NULL;
COMMIT;

