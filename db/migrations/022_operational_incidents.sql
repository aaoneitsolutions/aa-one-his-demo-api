BEGIN;
CREATE SCHEMA IF NOT EXISTS operations;
INSERT INTO platform.schema_migration(version,description) VALUES('022','operational incident and response evidence') ON CONFLICT DO NOTHING;
CREATE TABLE operations.incident(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),incident_no varchar(40) NOT NULL,
 title varchar(300) NOT NULL,severity varchar(10) NOT NULL CHECK(severity IN('SEV1','SEV2','SEV3','SEV4')),
 status varchar(20) NOT NULL DEFAULT 'declared' CHECK(status IN('declared','investigating','mitigated','resolved','closed')),
 patient_safety_impact boolean NOT NULL DEFAULT false,data_privacy_impact boolean NOT NULL DEFAULT false,summary text NOT NULL,
 declared_by uuid NOT NULL,incident_commander uuid NOT NULL,declared_at timestamptz NOT NULL DEFAULT now(),acknowledged_at timestamptz,mitigated_at timestamptz,resolved_at timestamptz,closed_at timestamptz,
 correlation_id uuid NOT NULL,FOREIGN KEY(declared_by,facility_id) REFERENCES platform.app_user(id,facility_id),FOREIGN KEY(incident_commander,facility_id) REFERENCES platform.app_user(id,facility_id),
 UNIQUE(facility_id,incident_no),UNIQUE(id,facility_id),CHECK(resolved_at IS NULL OR resolved_at>=declared_at),CHECK(closed_at IS NULL OR resolved_at IS NOT NULL)
);
CREATE TABLE operations.incident_event(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),incident_id uuid NOT NULL,event_type varchar(40) NOT NULL,
 details text NOT NULL,actor_id uuid NOT NULL,occurred_at timestamptz NOT NULL DEFAULT now(),correlation_id uuid NOT NULL,
 FOREIGN KEY(incident_id,facility_id) REFERENCES operations.incident(id,facility_id),FOREIGN KEY(actor_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE TABLE operations.post_incident_review(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),facility_id uuid NOT NULL REFERENCES platform.facility(id),incident_id uuid NOT NULL UNIQUE,
 root_cause text NOT NULL,safety_findings text,privacy_findings text,corrective_actions jsonb NOT NULL CHECK(jsonb_typeof(corrective_actions)='array'),
 authored_by uuid NOT NULL,reviewed_by uuid NOT NULL,approved_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(incident_id,facility_id) REFERENCES operations.incident(id,facility_id),FOREIGN KEY(authored_by,facility_id) REFERENCES platform.app_user(id,facility_id),
 FOREIGN KEY(reviewed_by,facility_id) REFERENCES platform.app_user(id,facility_id),CHECK(authored_by<>reviewed_by)
);
INSERT INTO platform.permission(code,resource,action) VALUES('operations.incident.create','incident','create'),('operations.incident.update','incident','update'),('operations.incident.read','incident','read'),('operations.incident.review','incident_review','approve') ON CONFLICT(code) DO NOTHING;
COMMIT;
