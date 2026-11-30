BEGIN;
CREATE SCHEMA IF NOT EXISTS master_data;
INSERT INTO platform.schema_migration(version,description) VALUES ('002','versioned master data') ON CONFLICT DO NOTHING;
CREATE TABLE master_data.code_system (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), canonical_uri varchar(300) NOT NULL UNIQUE, name varchar(160) NOT NULL,
 owner varchar(160), license_status varchar(30) NOT NULL DEFAULT 'verification_required' CHECK(license_status IN ('verification_required','authorized','restricted','expired')),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE master_data.code_version (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code_system_id uuid NOT NULL REFERENCES master_data.code_system(id),
 version varchar(80) NOT NULL, effective_from date, effective_to date, status varchar(20) NOT NULL DEFAULT 'staged' CHECK(status IN ('staged','approved','active','retired','rolled_back')),
 source_reference text, approved_by uuid, approved_at timestamptz, UNIQUE(code_system_id,version), CHECK(effective_to IS NULL OR effective_from IS NULL OR effective_to >= effective_from)
);
CREATE TABLE master_data.concept (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code_version_id uuid NOT NULL REFERENCES master_data.code_version(id),
 code varchar(80) NOT NULL, display varchar(300) NOT NULL, definition text, status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')),
 properties jsonb NOT NULL DEFAULT '{}'::jsonb, UNIQUE(code_version_id,code)
);
CREATE TABLE master_data.unit (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(40) NOT NULL UNIQUE, display varchar(100) NOT NULL, status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive'))
);
CREATE TABLE master_data.service_item (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), code varchar(40) NOT NULL,
 name varchar(200) NOT NULL, service_type varchar(40) NOT NULL, concept_id uuid REFERENCES master_data.concept(id),
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')), UNIQUE(facility_id,code), UNIQUE(id,facility_id)
);
CREATE TABLE master_data.medicine (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), code varchar(40) NOT NULL,
 generic_name varchar(200) NOT NULL, form varchar(100), strength varchar(100), unit_id uuid REFERENCES master_data.unit(id),
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive')), UNIQUE(facility_id,code)
);
COMMIT;

