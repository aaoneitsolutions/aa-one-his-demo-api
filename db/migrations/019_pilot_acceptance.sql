BEGIN;
CREATE SCHEMA IF NOT EXISTS assurance;
INSERT INTO platform.schema_migration(version,description) VALUES('019','pilot acceptance clinical safety and release evidence') ON CONFLICT DO NOTHING;

CREATE TABLE assurance.acceptance_run(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id),
 release_version varchar(40) NOT NULL, environment varchar(40) NOT NULL CHECK(environment IN('development','test','staging','pilot')),
 started_at timestamptz NOT NULL, completed_at timestamptz, status varchar(20) NOT NULL CHECK(status IN('planned','running','passed','failed','blocked')),
 synthetic_data_only boolean NOT NULL CHECK(synthetic_data_only), executed_by uuid NOT NULL, correlation_id uuid NOT NULL,
 FOREIGN KEY(executed_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK(completed_at IS NULL OR completed_at>=started_at), UNIQUE(id,facility_id)
);
CREATE TABLE assurance.acceptance_result(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), run_id uuid NOT NULL,
 requirement_id varchar(40) NOT NULL, acceptance_criterion_id varchar(50) NOT NULL, result varchar(20) NOT NULL CHECK(result IN('passed','failed','blocked','not_run')),
 evidence_reference varchar(500), notes text, recorded_by uuid NOT NULL, recorded_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(run_id,facility_id) REFERENCES assurance.acceptance_run(id,facility_id),
 FOREIGN KEY(recorded_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 CHECK(result<>'passed' OR evidence_reference IS NOT NULL), UNIQUE(run_id,acceptance_criterion_id)
);
CREATE TABLE assurance.clinical_safety_hazard(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), hazard_code varchar(40) NOT NULL,
 description text NOT NULL, severity varchar(20) NOT NULL CHECK(severity IN('low','moderate','high','critical')),
 status varchar(20) NOT NULL CHECK(status IN('open','mitigated','accepted','closed')), mitigation text NOT NULL,
 owner_id uuid NOT NULL, reviewed_by uuid, reviewed_at timestamptz, residual_risk varchar(20) CHECK(residual_risk IN('low','moderate','high','critical')),
 correlation_id uuid NOT NULL, FOREIGN KEY(owner_id,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(reviewed_by,facility_id) REFERENCES platform.app_user(id,facility_id), CHECK(reviewed_by IS NULL OR reviewed_by<>owner_id),
 CHECK(status='open' OR (reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL AND residual_risk IS NOT NULL)), UNIQUE(facility_id,hazard_code)
);
CREATE TABLE assurance.release_decision(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), run_id uuid NOT NULL,
 decision varchar(20) NOT NULL CHECK(decision IN('approved','rejected','conditional')), rationale text NOT NULL,
 decided_by uuid NOT NULL, executed_by uuid NOT NULL, decided_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(run_id,facility_id) REFERENCES assurance.acceptance_run(id,facility_id),
 FOREIGN KEY(decided_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(executed_by,facility_id) REFERENCES platform.app_user(id,facility_id), CHECK(decided_by<>executed_by), UNIQUE(run_id)
);
CREATE INDEX ix_acceptance_result_trace ON assurance.acceptance_result(facility_id,requirement_id,acceptance_criterion_id);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('assurance.evidence.record','assurance_evidence','create'),('assurance.evidence.read','assurance_evidence','read'),('assurance.release.decide','release_decision','approve')
ON CONFLICT(code) DO NOTHING;
COMMIT;
