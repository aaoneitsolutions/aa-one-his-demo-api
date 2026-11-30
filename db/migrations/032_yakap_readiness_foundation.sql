BEGIN;
CREATE SCHEMA IF NOT EXISTS primary_care;
INSERT INTO platform.schema_migration(version,description) VALUES('032','YAKAP readiness profiles with disabled exchange gate') ON CONFLICT DO NOTHING;

CREATE TABLE primary_care.program_profile (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  patient_id uuid NOT NULL,
  program_code varchar(40) NOT NULL CHECK (program_code = 'YAKAP'),
  member_identifier_ciphertext bytea,
  verification_status varchar(30) NOT NULL DEFAULT 'unverified' CHECK (verification_status IN ('unverified','pending','verified','rejected','expired')),
  verification_evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  effective_from date,
  effective_to date,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  row_version bigint NOT NULL DEFAULT 1,
  UNIQUE (id, facility_id),
  UNIQUE (facility_id, patient_id, program_code),
  FOREIGN KEY (patient_id, facility_id) REFERENCES patient.patient(id, facility_id),
  FOREIGN KEY (created_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK (effective_to IS NULL OR effective_from IS NULL OR effective_to >= effective_from)
);

CREATE TABLE primary_care.health_profile_version (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  program_profile_id uuid NOT NULL,
  schema_version varchar(50) NOT NULL,
  profile_payload jsonb NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','signed','superseded','void')),
  authored_by uuid NOT NULL,
  authored_at timestamptz NOT NULL DEFAULT now(),
  signed_by uuid,
  signed_at timestamptz,
  payload_sha256 char(64),
  UNIQUE (id, facility_id),
  FOREIGN KEY (program_profile_id, facility_id) REFERENCES primary_care.program_profile(id, facility_id),
  FOREIGN KEY (authored_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (signed_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK ((status = 'signed' AND signed_by IS NOT NULL AND signed_at IS NOT NULL AND payload_sha256 IS NOT NULL) OR status <> 'signed')
);

CREATE TABLE primary_care.empanelment_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  program_profile_id uuid NOT NULL,
  event_type varchar(30) NOT NULL CHECK (event_type IN ('recorded','verification_requested','verified','rejected','expired','corrected')),
  source varchar(80) NOT NULL,
  evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  actor_id uuid NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  correlation_id uuid NOT NULL,
  FOREIGN KEY (program_profile_id, facility_id) REFERENCES primary_care.program_profile(id, facility_id),
  FOREIGN KEY (actor_id, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE primary_care.exchange_gate (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  program_code varchar(40) NOT NULL CHECK (program_code = 'YAKAP'),
  environment varchar(20) NOT NULL CHECK (environment IN ('test','production')),
  enabled boolean NOT NULL DEFAULT false CHECK (enabled = false),
  certification_status varchar(30) NOT NULL DEFAULT 'not_certified' CHECK (certification_status IN ('not_certified','application','testing','certified','suspended','expired')),
  certification_reference varchar(120),
  certification_evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  schema_version varchar(50),
  updated_by uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (facility_id, program_code, environment),
  FOREIGN KEY (updated_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE INDEX ix_primary_profile_patient ON primary_care.program_profile(facility_id, patient_id);
CREATE INDEX ix_health_profile_program ON primary_care.health_profile_version(facility_id, program_profile_id, authored_at DESC);

INSERT INTO platform.permission(code,resource,action) VALUES
 ('yakap.profile.create','yakap_profile','create'),
 ('yakap.profile.read','yakap_profile','read'),
 ('yakap.health_profile.author','yakap_health_profile','create'),
 ('yakap.health_profile.sign','yakap_health_profile','sign'),
 ('yakap.empanelment.record','yakap_empanelment','create'),
 ('yakap.certification.read','yakap_certification','read')
ON CONFLICT(code) DO NOTHING;

COMMIT;
