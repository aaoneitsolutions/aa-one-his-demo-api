BEGIN;
CREATE SCHEMA IF NOT EXISTS interoperability;
INSERT INTO platform.schema_migration(version,description) VALUES('035','government interoperability synthetic qualification with disabled connections') ON CONFLICT DO NOTHING;

CREATE TABLE interoperability.conformance_profile (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_code varchar(100) NOT NULL,
  canonical_url varchar(500) NOT NULL,
  version varchar(80) NOT NULL,
  authority varchar(240) NOT NULL,
  standard_family varchar(40) NOT NULL CHECK (standard_family IN ('FHIR','PHIE','NHDR','PHILHEALTH','DOH_OTHER')),
  lifecycle_status varchar(30) NOT NULL CHECK (lifecycle_status IN ('draft','in_development','published_test','published_production','retired')),
  effective_from date,
  effective_to date,
  specification_sha256 char(64) NOT NULL,
  approved_for_synthetic_test boolean NOT NULL DEFAULT false,
  approved_for_production boolean NOT NULL DEFAULT false CHECK (approved_for_production = false),
  recorded_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (profile_code, version),
  CHECK (effective_to IS NULL OR effective_from IS NULL OR effective_to >= effective_from)
);

CREATE TABLE interoperability.qualification_run (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  endpoint_id uuid NOT NULL,
  conformance_profile_id uuid NOT NULL REFERENCES interoperability.conformance_profile(id),
  environment varchar(20) NOT NULL CHECK (environment = 'synthetic_test'),
  status varchar(30) NOT NULL DEFAULT 'planned' CHECK (status IN ('planned','running','passed','failed','superseded')),
  synthetic_data_only boolean NOT NULL CHECK (synthetic_data_only = true),
  initiated_by uuid NOT NULL,
  reviewed_by uuid,
  started_at timestamptz,
  completed_at timestamptz,
  evidence_manifest_sha256 char(64),
  UNIQUE (id, facility_id),
  FOREIGN KEY (endpoint_id, facility_id) REFERENCES interoperability.endpoint(id, facility_id),
  FOREIGN KEY (initiated_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (reviewed_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK (reviewed_by IS NULL OR reviewed_by <> initiated_by)
);

CREATE TABLE interoperability.qualification_test_result (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  qualification_run_id uuid NOT NULL,
  test_code varchar(100) NOT NULL,
  test_class varchar(30) NOT NULL CHECK (test_class IN ('positive','negative','duplicate','retry','consent_denial','security','reconciliation')),
  result varchar(20) NOT NULL CHECK (result IN ('pass','fail','blocked','not_run')),
  request_sha256 char(64),
  response_sha256 char(64),
  evidence_reference varchar(500) NOT NULL,
  finding text,
  executed_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (qualification_run_id, facility_id) REFERENCES interoperability.qualification_run(id, facility_id),
  UNIQUE (qualification_run_id, test_code)
);

CREATE TABLE interoperability.disclosure_decision (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  patient_id uuid NOT NULL,
  endpoint_id uuid NOT NULL,
  message_id varchar(200) NOT NULL,
  purpose_code varchar(80) NOT NULL,
  recipient_snapshot jsonb NOT NULL,
  requested_scope jsonb NOT NULL,
  authority_snapshot jsonb NOT NULL,
  decision varchar(20) NOT NULL CHECK (decision IN ('permit','deny','not_applicable')),
  reason_codes jsonb NOT NULL,
  decided_at timestamptz NOT NULL DEFAULT now(),
  decision_sha256 char(64) NOT NULL,
  FOREIGN KEY (patient_id, facility_id) REFERENCES patient.patient(id, facility_id),
  FOREIGN KEY (endpoint_id, facility_id) REFERENCES interoperability.endpoint(id, facility_id),
  UNIQUE (endpoint_id, message_id)
);

CREATE TABLE interoperability.external_connection_gate (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  endpoint_id uuid NOT NULL,
  destination_class varchar(30) NOT NULL CHECK (destination_class IN ('PHIE','NHDR','DOH','PHILHEALTH')),
  environment varchar(20) NOT NULL CHECK (environment IN ('test','production')),
  enabled boolean NOT NULL DEFAULT false CHECK (enabled = false),
  conformance_status varchar(30) NOT NULL DEFAULT 'not_qualified' CHECK (conformance_status IN ('not_qualified','testing','qualified','failed','expired','suspended')),
  security_status varchar(30) NOT NULL DEFAULT 'not_approved' CHECK (security_status IN ('not_approved','assessment','approved','expired','suspended')),
  privacy_status varchar(30) NOT NULL DEFAULT 'not_approved' CHECK (privacy_status IN ('not_approved','assessment','approved','expired','suspended')),
  authorization_status varchar(30) NOT NULL DEFAULT 'not_authorized' CHECK (authorization_status IN ('not_authorized','application','authorized','expired','suspended')),
  evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_by uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (endpoint_id, facility_id) REFERENCES interoperability.endpoint(id, facility_id),
  FOREIGN KEY (updated_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  UNIQUE (facility_id, endpoint_id, environment)
);

CREATE INDEX ix_qualification_profile ON interoperability.qualification_run(facility_id, conformance_profile_id, started_at DESC);
CREATE INDEX ix_disclosure_patient ON interoperability.disclosure_decision(facility_id, patient_id, decided_at DESC);

INSERT INTO platform.permission(code,resource,action) VALUES
 ('interop.profile.read','conformance_profile','read'),
 ('interop.qualification.run','qualification_run','execute'),
 ('interop.qualification.review','qualification_run','review'),
 ('interop.disclosure.review','disclosure_decision','review'),
 ('interop.connection.read','external_connection','read')
ON CONFLICT(code) DO NOTHING;

COMMIT;
