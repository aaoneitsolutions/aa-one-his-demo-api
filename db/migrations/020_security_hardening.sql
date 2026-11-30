BEGIN;
CREATE SCHEMA IF NOT EXISTS security;
INSERT INTO platform.schema_migration(version,description) VALUES('020','security rate limit mfa emergency access and audit export evidence') ON CONFLICT DO NOTHING;
CREATE TABLE security.rate_limit_bucket(
 key_hash char(64) PRIMARY KEY, window_started_at timestamptz NOT NULL, request_count integer NOT NULL CHECK(request_count>0), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE security.mfa_credential(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),user_id uuid NOT NULL,
 credential_type varchar(30) NOT NULL CHECK(credential_type IN('webauthn','totp_external','identity_provider')),
 external_credential_id varchar(500) NOT NULL,public_key text,sign_count bigint NOT NULL DEFAULT 0 CHECK(sign_count>=0),
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN('active','suspended','revoked')),created_at timestamptz NOT NULL DEFAULT now(),last_used_at timestamptz,
 FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id),UNIQUE(facility_id,user_id,external_credential_id)
);
CREATE TABLE security.emergency_access_request(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),requester_id uuid NOT NULL,
 patient_id uuid NOT NULL,reason text NOT NULL,requested_scope text[] NOT NULL CHECK(cardinality(requested_scope)>0),
 status varchar(20) NOT NULL DEFAULT 'requested' CHECK(status IN('requested','approved','rejected','expired','revoked')),
 requested_at timestamptz NOT NULL DEFAULT now(),expires_at timestamptz NOT NULL,approved_by uuid,decided_at timestamptz,decision_reason text,correlation_id uuid NOT NULL,
 FOREIGN KEY(requester_id,facility_id) REFERENCES platform.app_user(id,facility_id),FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
 FOREIGN KEY(approved_by,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(expires_at>requested_at AND expires_at<=requested_at+interval '2 hours'),
 CHECK(approved_by IS NULL OR approved_by<>requester_id),CHECK(status='requested' OR (decided_at IS NOT NULL AND decision_reason IS NOT NULL)),UNIQUE(id,facility_id)
);
CREATE TABLE security.audit_export_job(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),requested_by uuid NOT NULL,approved_by uuid,
 range_start timestamptz NOT NULL,range_end timestamptz NOT NULL,filter_json jsonb NOT NULL DEFAULT '{}'::jsonb,
 status varchar(20) NOT NULL DEFAULT 'requested' CHECK(status IN('requested','approved','rejected','processing','completed','failed','expired')),
 requested_at timestamptz NOT NULL DEFAULT now(),decided_at timestamptz,completed_at timestamptz,encrypted boolean NOT NULL DEFAULT false,
 output_sha256 char(64),output_location varchar(500),correlation_id uuid NOT NULL,
 FOREIGN KEY(requested_by,facility_id) REFERENCES platform.app_user(id,facility_id),FOREIGN KEY(approved_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK(range_end>range_start),CHECK(approved_by IS NULL OR approved_by<>requested_by),
 CHECK(status<>'completed' OR (completed_at IS NOT NULL AND encrypted AND output_sha256 IS NOT NULL AND output_location IS NOT NULL)),UNIQUE(id,facility_id)
);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('security.emergency.request','emergency_access','create'),('security.emergency.approve','emergency_access','approve'),
 ('security.audit_export.request','audit_export','create'),('security.audit_export.approve','audit_export','approve'),('security.audit_export.read','audit_export','read')
ON CONFLICT(code) DO NOTHING;
COMMIT;
