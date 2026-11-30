BEGIN;
INSERT INTO platform.schema_migration(version, description) VALUES ('040','Management reporting permissions') ON CONFLICT (version) DO NOTHING;
INSERT INTO platform.permission(code,resource,action) VALUES
 ('reports.read','reports','read'),('reports.export','reports','export')
ON CONFLICT (code) DO NOTHING;
INSERT INTO platform.role_permission(role_id,permission_id)
SELECT r.id,p.id FROM platform.role r CROSS JOIN platform.permission p
WHERE r.code IN ('SYNTHETIC_DEMO_ADMIN','SYSTEM_ADMIN','FACILITY_ADMIN','MANAGEMENT') AND p.code IN ('reports.read','reports.export')
ON CONFLICT DO NOTHING;
COMMIT;
