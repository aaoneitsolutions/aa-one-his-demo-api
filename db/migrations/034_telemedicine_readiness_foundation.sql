BEGIN;
CREATE SCHEMA IF NOT EXISTS telemedicine;
INSERT INTO platform.schema_migration(version,description) VALUES('034','telemedicine safety foundation with disabled provider gate and recording') ON CONFLICT DO NOTHING;

CREATE TABLE telemedicine.appointment (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  patient_id uuid NOT NULL,
  clinician_user_id uuid NOT NULL,
  encounter_id uuid,
  appointment_reference varchar(50) NOT NULL,
  scheduled_start timestamptz NOT NULL,
  scheduled_end timestamptz NOT NULL,
  modality varchar(20) NOT NULL CHECK (modality IN ('video','audio','secure_message')),
  status varchar(30) NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled','checked_in','ready','in_progress','completed','rescheduled','cancelled','no_show','escalated','connection_failed')),
  clinical_suitability varchar(30) NOT NULL DEFAULT 'not_assessed' CHECK (clinical_suitability IN ('not_assessed','suitable','not_suitable','emergency')),
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  row_version bigint NOT NULL DEFAULT 1,
  UNIQUE (id, facility_id),
  UNIQUE (facility_id, appointment_reference),
  FOREIGN KEY (patient_id, facility_id) REFERENCES patient.patient(id, facility_id),
  FOREIGN KEY (clinician_user_id, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (encounter_id, facility_id) REFERENCES encounter.encounter(id, facility_id),
  FOREIGN KEY (created_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK (scheduled_end > scheduled_start)
);

CREATE TABLE telemedicine.safety_verification (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  appointment_id uuid NOT NULL,
  patient_identity_status varchar(20) NOT NULL CHECK (patient_identity_status IN ('pending','verified','failed','exception')),
  clinician_authorization_status varchar(20) NOT NULL CHECK (clinician_authorization_status IN ('pending','verified','failed','expired')),
  consent_status varchar(20) NOT NULL CHECK (consent_status IN ('pending','accepted','declined','withdrawn')),
  current_location_ciphertext bytea,
  emergency_contact_ciphertext bytea,
  location_confirmed_at timestamptz,
  red_flag_status varchar(20) NOT NULL DEFAULT 'not_screened' CHECK (red_flag_status IN ('not_screened','clear','positive')),
  verification_evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  verified_by uuid NOT NULL,
  verified_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (id, facility_id),
  UNIQUE (appointment_id),
  FOREIGN KEY (appointment_id, facility_id) REFERENCES telemedicine.appointment(id, facility_id),
  FOREIGN KEY (verified_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK ((consent_status <> 'accepted') OR (current_location_ciphertext IS NOT NULL AND emergency_contact_ciphertext IS NOT NULL AND location_confirmed_at IS NOT NULL))
);

CREATE TABLE telemedicine.consent_evidence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  appointment_id uuid NOT NULL,
  document_version varchar(50) NOT NULL,
  decision varchar(20) NOT NULL CHECK (decision IN ('accepted','declined','withdrawn')),
  participant_role varchar(30) NOT NULL CHECK (participant_role IN ('patient','parent','guardian','authorized_representative')),
  channel varchar(20) NOT NULL CHECK (channel IN ('portal','verbal_witnessed','signed_document')),
  evidence_sha256 char(64) NOT NULL,
  recorded_by uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (appointment_id, facility_id) REFERENCES telemedicine.appointment(id, facility_id),
  FOREIGN KEY (recorded_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE telemedicine.session_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  appointment_id uuid NOT NULL,
  event_type varchar(30) NOT NULL CHECK (event_type IN ('checked_in','verification_passed','verification_failed','joined','interrupted','reconnected','fallback_used','ended','escalated')),
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  actor_id uuid,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  correlation_id uuid NOT NULL,
  FOREIGN KEY (appointment_id, facility_id) REFERENCES telemedicine.appointment(id, facility_id),
  FOREIGN KEY (actor_id, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE telemedicine.emergency_escalation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  appointment_id uuid NOT NULL,
  trigger_reason text NOT NULL,
  disposition varchar(30) NOT NULL CHECK (disposition IN ('local_emergency_services','emergency_department','receiving_facility','in_person_urgent_care','other')),
  receiving_party varchar(240),
  handoff_at timestamptz,
  acknowledgement_at timestamptz,
  initiated_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (appointment_id, facility_id) REFERENCES telemedicine.appointment(id, facility_id),
  FOREIGN KEY (initiated_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE telemedicine.provider_gate (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  provider_code varchar(80) NOT NULL,
  environment varchar(20) NOT NULL CHECK (environment IN ('test','production')),
  enabled boolean NOT NULL DEFAULT false CHECK (enabled = false),
  security_approval_status varchar(30) NOT NULL DEFAULT 'not_approved' CHECK (security_approval_status IN ('not_approved','assessment','approved','suspended','expired')),
  privacy_approval_status varchar(30) NOT NULL DEFAULT 'not_approved' CHECK (privacy_approval_status IN ('not_approved','assessment','approved','suspended','expired')),
  clinical_approval_status varchar(30) NOT NULL DEFAULT 'not_approved' CHECK (clinical_approval_status IN ('not_approved','assessment','approved','suspended','expired')),
  recording_enabled boolean NOT NULL DEFAULT false CHECK (recording_enabled = false),
  approval_evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_by uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (facility_id, provider_code, environment),
  FOREIGN KEY (updated_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE INDEX ix_telemed_patient ON telemedicine.appointment(facility_id, patient_id, scheduled_start DESC);
CREATE INDEX ix_telemed_queue ON telemedicine.appointment(facility_id, status, scheduled_start);

INSERT INTO platform.permission(code,resource,action) VALUES
 ('telemedicine.appointment.create','telemedicine_appointment','create'),
 ('telemedicine.appointment.read','telemedicine_appointment','read'),
 ('telemedicine.verify','telemedicine_verification','create'),
 ('telemedicine.session.start','telemedicine_session','start'),
 ('telemedicine.encounter.document','telemedicine_encounter','create'),
 ('telemedicine.escalate','telemedicine_escalation','create')
ON CONFLICT(code) DO NOTHING;

COMMIT;
