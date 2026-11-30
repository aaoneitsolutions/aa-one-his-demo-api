BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('006','named-user authentication and sessions') ON CONFLICT DO NOTHING;
CREATE TABLE platform.user_credential (
  user_id uuid PRIMARY KEY REFERENCES platform.app_user(id),
  password_hash text NOT NULL,
  password_changed_at timestamptz NOT NULL DEFAULT now(),
  must_change_password boolean NOT NULL DEFAULT true,
  failed_attempts integer NOT NULL DEFAULT 0 CHECK(failed_attempts >= 0),
  locked_until timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE platform.user_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  user_id uuid NOT NULL,
  token_hash char(64) NOT NULL UNIQUE,
  mfa_level smallint NOT NULL DEFAULT 0 CHECK(mfa_level BETWEEN 0 AND 2),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz,
  revoke_reason varchar(120),
  FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id),
  CHECK(expires_at > created_at)
);
CREATE INDEX ix_session_active_hash ON platform.user_session(token_hash) WHERE revoked_at IS NULL;
CREATE INDEX ix_session_user_active ON platform.user_session(user_id,expires_at) WHERE revoked_at IS NULL;
CREATE TABLE platform.authentication_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid REFERENCES platform.facility(id),
  user_id uuid REFERENCES platform.app_user(id),
  attempted_facility_code varchar(30),
  attempted_username citext,
  event_type varchar(40) NOT NULL CHECK(event_type IN ('login_success','login_failure','logout','session_denied','password_changed')),
  outcome varchar(20) NOT NULL CHECK(outcome IN ('success','denied','failure')),
  reason_code varchar(80),
  source_ip inet,
  user_agent varchar(500),
  correlation_id uuid NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_auth_event_time ON platform.authentication_event(occurred_at DESC);
CREATE INDEX ix_auth_event_user_time ON platform.authentication_event(user_id,occurred_at DESC) WHERE user_id IS NOT NULL;
COMMIT;
