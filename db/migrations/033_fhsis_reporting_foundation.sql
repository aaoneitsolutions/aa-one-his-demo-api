BEGIN;
CREATE SCHEMA IF NOT EXISTS public_health;
INSERT INTO platform.schema_migration(version,description) VALUES('033','versioned FHSIS reporting and synthetic-only qualification') ON CONFLICT DO NOTHING;

CREATE TABLE public_health.indicator_set (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  program_code varchar(40) NOT NULL CHECK (program_code = 'FHSIS'),
  version varchar(50) NOT NULL,
  title varchar(240) NOT NULL,
  source_authority varchar(240) NOT NULL,
  source_reference varchar(500) NOT NULL,
  effective_from date NOT NULL,
  effective_to date,
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','approved','retired')),
  approved_by uuid,
  approved_at timestamptz,
  UNIQUE (program_code, version),
  CHECK (effective_to IS NULL OR effective_to >= effective_from),
  CHECK ((status = 'approved' AND approved_by IS NOT NULL AND approved_at IS NOT NULL) OR status <> 'approved')
);

CREATE TABLE public_health.indicator_definition (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  indicator_set_id uuid NOT NULL REFERENCES public_health.indicator_set(id),
  code varchar(80) NOT NULL,
  title varchar(300) NOT NULL,
  definition text NOT NULL,
  numerator_rule jsonb NOT NULL,
  denominator_rule jsonb,
  disaggregation_dimensions jsonb NOT NULL DEFAULT '[]'::jsonb,
  reporting_frequency varchar(20) NOT NULL CHECK (reporting_frequency IN ('monthly','quarterly','annual')),
  source_mapping jsonb NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','approved','retired')),
  UNIQUE (indicator_set_id, code),
  UNIQUE (id, indicator_set_id)
);

CREATE TABLE public_health.reporting_period (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  period_type varchar(20) NOT NULL CHECK (period_type IN ('monthly','quarterly','annual')),
  period_start date NOT NULL,
  period_end date NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','calculated','reviewed','approved','locked','reopened','superseded')),
  prepared_by uuid NOT NULL,
  reviewed_by uuid,
  approved_by uuid,
  locked_at timestamptz,
  row_version bigint NOT NULL DEFAULT 1,
  UNIQUE (id, facility_id),
  UNIQUE (facility_id, period_type, period_start, period_end, row_version),
  FOREIGN KEY (prepared_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (reviewed_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (approved_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK (period_end >= period_start),
  CHECK (approved_by IS NULL OR approved_by <> prepared_by)
);

CREATE TABLE public_health.calculation_run (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  reporting_period_id uuid NOT NULL,
  indicator_set_id uuid NOT NULL REFERENCES public_health.indicator_set(id),
  status varchar(20) NOT NULL CHECK (status IN ('running','completed','failed','superseded')),
  synthetic_data_only boolean NOT NULL CHECK (synthetic_data_only = true),
  source_cutoff_at timestamptz NOT NULL,
  started_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  payload_sha256 char(64),
  initiated_by uuid NOT NULL,
  UNIQUE (id, facility_id),
  FOREIGN KEY (reporting_period_id, facility_id) REFERENCES public_health.reporting_period(id, facility_id),
  FOREIGN KEY (initiated_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE public_health.indicator_value (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  calculation_run_id uuid NOT NULL,
  indicator_id uuid NOT NULL,
  dimension_values jsonb NOT NULL DEFAULT '{}'::jsonb,
  numerator numeric(18,4) NOT NULL,
  denominator numeric(18,4),
  result_value numeric(18,4),
  source_record_count integer NOT NULL CHECK (source_record_count >= 0),
  provenance jsonb NOT NULL,
  value_sha256 char(64) NOT NULL,
  UNIQUE (id, facility_id),
  FOREIGN KEY (calculation_run_id, facility_id) REFERENCES public_health.calculation_run(id, facility_id),
  FOREIGN KEY (indicator_id) REFERENCES public_health.indicator_definition(id)
);

CREATE TABLE public_health.quality_finding (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  calculation_run_id uuid NOT NULL,
  indicator_value_id uuid,
  severity varchar(20) NOT NULL CHECK (severity IN ('error','warning','information')),
  rule_code varchar(80) NOT NULL,
  message text NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'open' CHECK (status IN ('open','resolved','accepted','superseded')),
  resolution text,
  resolved_by uuid,
  resolved_at timestamptz,
  FOREIGN KEY (calculation_run_id, facility_id) REFERENCES public_health.calculation_run(id, facility_id),
  FOREIGN KEY (indicator_value_id, facility_id) REFERENCES public_health.indicator_value(id, facility_id),
  FOREIGN KEY (resolved_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE TABLE public_health.submission_gate (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  destination varchar(40) NOT NULL CHECK (destination = 'DOH_FHSIS'),
  enabled boolean NOT NULL DEFAULT false CHECK (enabled = false),
  official_format_version varchar(80),
  authorization_evidence jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_by uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (facility_id, destination),
  FOREIGN KEY (updated_by, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE INDEX ix_fhsis_period ON public_health.reporting_period(facility_id, period_start DESC);
CREATE INDEX ix_fhsis_values ON public_health.indicator_value(facility_id, calculation_run_id, indicator_id);

INSERT INTO platform.permission(code,resource,action) VALUES
 ('fhsis.indicator.read','fhsis_indicator','read'),
 ('fhsis.period.create','fhsis_period','create'),
 ('fhsis.calculate','fhsis_report','calculate'),
 ('fhsis.review','fhsis_report','review'),
 ('fhsis.approve','fhsis_report','approve'),
 ('fhsis.lock','fhsis_report','lock'),
 ('fhsis.reopen','fhsis_report','reopen')
ON CONFLICT(code) DO NOTHING;

COMMIT;
