\set ON_ERROR_STOP on
-- Run as a controlled database administrator after replacing role ownership to match local policy.
-- Passwords and login attributes are intentionally provisioned outside source control.
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='aaone_runtime') THEN CREATE ROLE aaone_runtime NOLOGIN; END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='aaone_migrator') THEN CREATE ROLE aaone_migrator NOLOGIN; END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='aaone_audit_reader') THEN CREATE ROLE aaone_audit_reader NOLOGIN; END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='aaone_backup') THEN CREATE ROLE aaone_backup NOLOGIN; END IF;
END $$;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA platform,patient,encounter,clinical,inpatient,pharmacy,inventory,billing,claims,sharing,control,resilience,assurance,security FROM PUBLIC;
GRANT USAGE ON SCHEMA platform,patient,encounter,clinical,inpatient,pharmacy,inventory,billing,claims,sharing,control,resilience,assurance,security TO aaone_runtime;
GRANT SELECT,INSERT,UPDATE ON ALL TABLES IN SCHEMA platform,patient,encounter,clinical,inpatient,pharmacy,inventory,billing,claims,sharing,control,resilience,assurance,security TO aaone_runtime;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA platform,patient,encounter,clinical,inpatient,pharmacy,inventory,billing,claims,sharing,control,resilience,assurance,security TO aaone_runtime;
GRANT USAGE ON SCHEMA platform TO aaone_audit_reader;
GRANT SELECT ON platform.audit_event,platform.authentication_event TO aaone_audit_reader;
GRANT pg_read_all_data TO aaone_backup;
-- aaone_migrator receives object-owner privileges only through an approved deployment procedure.
