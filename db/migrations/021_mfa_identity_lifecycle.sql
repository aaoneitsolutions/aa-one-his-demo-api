BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES('021','replay resistant mfa step up and controlled identity lifecycle') ON CONFLICT DO NOTHING;
ALTER TABLE platform.user_session ADD COLUMN mfa_verified_at timestamptz;
ALTER TABLE platform.user_session ADD COLUMN mfa_expires_at timestamptz;
ALTER TABLE platform.user_session ADD COLUMN mfa_provider_subject varchar(500);
ALTER TABLE platform.user_session ADD CONSTRAINT ck_session_mfa_expiry CHECK((mfa_level=0 AND mfa_expires_at IS NULL) OR (mfa_level>0 AND mfa_verified_at IS NOT NULL AND mfa_expires_at>mfa_verified_at));
CREATE TABLE security.mfa_challenge(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),session_id uuid NOT NULL REFERENCES platform.user_session(id),facility_id uuid NOT NULL REFERENCES platform.facility(id),
 user_id uuid NOT NULL,challenge_hash char(64) NOT NULL UNIQUE,created_at timestamptz NOT NULL DEFAULT now(),expires_at timestamptz NOT NULL,used_at timestamptz,
 correlation_id uuid NOT NULL,FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(expires_at>created_at AND expires_at<=created_at+interval '10 minutes')
);
CREATE TABLE security.mfa_assertion_event(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),user_id uuid NOT NULL,session_id uuid NOT NULL REFERENCES platform.user_session(id),
 provider_issuer varchar(500) NOT NULL,provider_subject varchar(500) NOT NULL,assertion_jti varchar(200) NOT NULL UNIQUE,assurance_level smallint NOT NULL CHECK(assurance_level BETWEEN 1 AND 2),
 outcome varchar(20) NOT NULL CHECK(outcome IN('success','denied')),reason_code varchar(100),occurred_at timestamptz NOT NULL DEFAULT now(),correlation_id uuid NOT NULL,
 FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE TABLE security.identity_action_request(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),target_user_id uuid NOT NULL,requested_by uuid NOT NULL,
 action varchar(30) NOT NULL CHECK(action IN('disable_user','unlock_user','force_password_change','revoke_mfa')),
 reason text NOT NULL,status varchar(20) NOT NULL DEFAULT 'requested' CHECK(status IN('requested','approved','rejected','applied','failed')),
 requested_at timestamptz NOT NULL DEFAULT now(),approved_by uuid,decided_at timestamptz,decision_reason text,applied_at timestamptz,correlation_id uuid NOT NULL,
 FOREIGN KEY(target_user_id,facility_id) REFERENCES platform.app_user(id,facility_id),FOREIGN KEY(requested_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(approved_by,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(target_user_id<>requested_by),CHECK(approved_by IS NULL OR approved_by<>requested_by),
 CHECK(status='requested' OR (approved_by IS NOT NULL AND decided_at IS NOT NULL AND decision_reason IS NOT NULL)),UNIQUE(id,facility_id)
);
CREATE TABLE security.access_review_campaign(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),name varchar(200) NOT NULL,due_at timestamptz NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'open' CHECK(status IN('open','completed','cancelled')),created_by uuid NOT NULL,created_at timestamptz NOT NULL DEFAULT now(),completed_at timestamptz,
 correlation_id uuid NOT NULL,FOREIGN KEY(created_by,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(due_at>created_at),UNIQUE(id,facility_id)
);
CREATE TABLE security.access_review_item(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),campaign_id uuid NOT NULL,user_id uuid NOT NULL,role_id uuid NOT NULL REFERENCES platform.role(id),
 decision varchar(20) CHECK(decision IN('retain','remove','modify')),reviewed_by uuid,reviewed_at timestamptz,notes text,
 FOREIGN KEY(campaign_id,facility_id) REFERENCES security.access_review_campaign(id,facility_id),FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(reviewed_by,facility_id) REFERENCES platform.app_user(id,facility_id),UNIQUE(campaign_id,user_id,role_id)
);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('security.identity.request','identity_action','create'),('security.identity.approve','identity_action','approve'),('security.access_review.manage','access_review','manage')
ON CONFLICT(code) DO NOTHING;
COMMIT;
