BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('039','versioned Philippine PSGC address and HMO master data') ON CONFLICT DO NOTHING;
CREATE TABLE IF NOT EXISTS master_data.psgc_version(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), version_label varchar(40) NOT NULL UNIQUE,
 source_name varchar(200) NOT NULL, source_url varchar(500) NOT NULL, effective_date date NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('draft','active','retired')),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS master_data.psgc_area(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), version_id uuid NOT NULL REFERENCES master_data.psgc_version(id),
 code varchar(20) NOT NULL, name varchar(200) NOT NULL, level_code varchar(20) NOT NULL CHECK(level_code IN ('REGION','PROVINCE','CITY_MUNICIPALITY','BARANGAY')),
 parent_id uuid REFERENCES master_data.psgc_area(id), is_active boolean NOT NULL DEFAULT true,
 UNIQUE(version_id,code)
);
CREATE INDEX IF NOT EXISTS ix_psgc_area_parent ON master_data.psgc_area(version_id,parent_id,level_code,name);
CREATE TABLE IF NOT EXISTS master_data.hmo_company(
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), legal_name varchar(240) NOT NULL UNIQUE, display_name varchar(240) NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'active' CHECK(status IN ('active','inactive','pending_verification')),
 source_note varchar(240), created_at timestamptz NOT NULL DEFAULT now()
);
COMMIT;
