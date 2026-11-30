BEGIN;
CREATE SCHEMA IF NOT EXISTS pilot;
INSERT INTO platform.schema_migration(version,description) VALUES('024','controlled pilot and installation qualification evidence') ON CONFLICT DO NOTHING;

CREATE TABLE pilot.site(
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL UNIQUE REFERENCES platform.facility(id),
  site_code varchar(40) NOT NULL UNIQUE,
  environment varchar(20) NOT NULL CHECK(environment IN('pilot','test')),
  synthetic_data_only boolean NOT NULL DEFAULT true CHECK(synthetic_data_only),
  real_patient_data_authorized boolean NOT NULL DEFAULT false CHECK(NOT real_patient_data_authorized),
  network_mode varchar(20) NOT NULL CHECK(network_mode IN('lan_only','lan_with_controlled_remote_support')),
  approved_scope text NOT NULL,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY(created_by,facility_id) REFERENCES platform.app_user(id,facility_id)
);

CREATE TABLE pilot.qualification_run(
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  site_id uuid NOT NULL REFERENCES pilot.site(id),
  upgrade_run_id uuid REFERENCES deployment.upgrade_run(id),
  protocol_version varchar(30) NOT NULL,
  release_version varchar(40) NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'planned' CHECK(status IN('planned','executing','passed','failed','blocked','superseded')),
  executed_by uuid NOT NULL,
  reviewed_by uuid NOT NULL,
  started_at timestamptz,
  completed_at timestamptz,
  CHECK(executed_by<>reviewed_by),
  CHECK(completed_at IS NULL OR started_at IS NOT NULL AND completed_at>=started_at),
  FOREIGN KEY(executed_by,facility_id) REFERENCES platform.app_user(id,facility_id),
  FOREIGN KEY(reviewed_by,facility_id) REFERENCES platform.app_user(id,facility_id),
  UNIQUE(id,facility_id)
);

CREATE TABLE pilot.qualification_check(
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  qualification_run_id uuid NOT NULL,
  requirement_id varchar(40) NOT NULL,
  result varchar(20) NOT NULL CHECK(result IN('passed','failed','blocked','not_run','not_applicable')),
  expected_result text NOT NULL,
  observed_result text,
  evidence_reference varchar(500),
  executed_by uuid NOT NULL,
  executed_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY(qualification_run_id,facility_id) REFERENCES pilot.qualification_run(id,facility_id),
  FOREIGN KEY(executed_by,facility_id) REFERENCES platform.app_user(id,facility_id),
  CHECK(result NOT IN('passed','not_applicable') OR evidence_reference IS NOT NULL),
  CHECK(result<>'passed' OR observed_result IS NOT NULL),
  UNIQUE(qualification_run_id,requirement_id)
);

CREATE TABLE pilot.deviation(
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  qualification_run_id uuid NOT NULL,
  deviation_code varchar(40) NOT NULL,
  severity varchar(20) NOT NULL CHECK(severity IN('low','medium','high','critical')),
  description text NOT NULL,
  disposition varchar(20) NOT NULL DEFAULT 'open' CHECK(disposition IN('open','accepted','corrected','rejected')),
  owner_id uuid NOT NULL,
  closed_at timestamptz,
  FOREIGN KEY(qualification_run_id,facility_id) REFERENCES pilot.qualification_run(id,facility_id),
  FOREIGN KEY(owner_id,facility_id) REFERENCES platform.app_user(id,facility_id),
  CHECK(disposition='open' OR closed_at IS NOT NULL),
  UNIQUE(qualification_run_id,deviation_code)
);

CREATE TABLE pilot.readiness_decision(
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  qualification_run_id uuid NOT NULL UNIQUE,
  decision varchar(30) NOT NULL CHECK(decision IN('approved_synthetic_pilot','rejected','deferred')),
  rationale text NOT NULL,
  decided_by uuid NOT NULL,
  decided_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY(qualification_run_id,facility_id) REFERENCES pilot.qualification_run(id,facility_id),
  FOREIGN KEY(decided_by,facility_id) REFERENCES platform.app_user(id,facility_id)
);

INSERT INTO platform.permission(code,resource,action) VALUES
('pilot.site.manage','pilot_site','manage'),
('pilot.qualification.execute','qualification','execute'),
('pilot.qualification.review','qualification','review'),
('pilot.readiness.decide','readiness_decision','approve')
ON CONFLICT(code) DO NOTHING;
COMMIT;
