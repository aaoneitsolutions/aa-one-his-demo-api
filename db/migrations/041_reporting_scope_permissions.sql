BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('041','Reporting scope permissions') ON CONFLICT DO NOTHING;
INSERT INTO platform.permission(code,resource,action) VALUES
 ('reports.patient.read','reports.patient','read'),('reports.finance.read','reports.finance','read')
ON CONFLICT(code) DO NOTHING;
INSERT INTO platform.role_permission(role_id,permission_id)
SELECT r.id,p.id FROM platform.role r CROSS JOIN platform.permission p
WHERE r.code IN ('SYNTHETIC_DEMO_ADMIN','SYSTEM_ADMIN','FACILITY_ADMIN','MANAGEMENT')
AND p.code IN ('reports.patient.read','reports.finance.read') ON CONFLICT DO NOTHING;
COMMIT;
