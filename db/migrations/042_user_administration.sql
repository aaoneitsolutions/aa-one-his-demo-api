BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('042','User and role administration permissions') ON CONFLICT DO NOTHING;
INSERT INTO platform.permission(code,resource,action) VALUES ('admin.users.read','admin.users','read'),('admin.users.manage','admin.users','manage'),('admin.roles.manage','admin.roles','manage') ON CONFLICT(code) DO NOTHING;
INSERT INTO platform.role_permission(role_id,permission_id)
SELECT r.id,p.id FROM platform.role r CROSS JOIN platform.permission p WHERE r.code IN ('SYNTHETIC_DEMO_ADMIN','SYSTEM_ADMIN','FACILITY_ADMIN') AND p.code IN ('admin.users.read','admin.users.manage','admin.roles.manage') ON CONFLICT DO NOTHING;
COMMIT;
