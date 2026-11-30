BEGIN;
CREATE SCHEMA IF NOT EXISTS billing;
INSERT INTO platform.schema_migration(version,description) VALUES('031','hospital statement of account snapshots and allocations') ON CONFLICT DO NOTHING;

CREATE TABLE billing.soa_snapshot (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  patient_id uuid NOT NULL,
  encounter_id uuid NOT NULL,
  soa_reference varchar(50) NOT NULL,
  version integer NOT NULL DEFAULT 1 CHECK (version > 0),
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','final','superseded','void')),
  patient_snapshot jsonb NOT NULL,
  encounter_snapshot jsonb NOT NULL,
  clinical_snapshot jsonb NOT NULL,
  gross_amount numeric(14,2) NOT NULL CHECK (gross_amount >= 0),
  vat_exempt_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (vat_exempt_amount >= 0),
  discount_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  assistance_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (assistance_amount >= 0),
  philhealth_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (philhealth_amount >= 0),
  patient_amount numeric(14,2) NOT NULL CHECK (patient_amount >= 0),
  paid_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (paid_amount >= 0),
  balance_due numeric(14,2) NOT NULL CHECK (balance_due >= 0),
  finalized_by uuid,
  finalized_at timestamptz,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (facility_id, soa_reference, version),
  UNIQUE (id, facility_id),
  FOREIGN KEY (patient_id, facility_id) REFERENCES patient.patient(id, facility_id),
  FOREIGN KEY (encounter_id, facility_id) REFERENCES encounter.encounter(id, facility_id),
  FOREIGN KEY (created_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  FOREIGN KEY (finalized_by, facility_id) REFERENCES platform.app_user(id, facility_id),
  CHECK (patient_amount = gross_amount - vat_exempt_amount - discount_amount - assistance_amount - philhealth_amount),
  CHECK (balance_due = patient_amount - paid_amount),
  CHECK ((status = 'final' AND finalized_by IS NOT NULL AND finalized_at IS NOT NULL) OR status <> 'final')
);

CREATE TABLE billing.soa_line_snapshot (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  soa_id uuid NOT NULL,
  source_charge_id uuid,
  section varchar(30) NOT NULL CHECK (section IN ('HCI','PROFESSIONAL_FEE')),
  category_code varchar(50) NOT NULL,
  description varchar(300) NOT NULL,
  provider_snapshot jsonb,
  gross_amount numeric(14,2) NOT NULL CHECK (gross_amount >= 0),
  vat_exempt_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (vat_exempt_amount >= 0),
  discount_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  assistance_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (assistance_amount >= 0),
  philhealth_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (philhealth_amount >= 0),
  patient_amount numeric(14,2) NOT NULL CHECK (patient_amount >= 0),
  display_order integer NOT NULL CHECK (display_order > 0),
  UNIQUE (id, facility_id),
  FOREIGN KEY (soa_id, facility_id) REFERENCES billing.soa_snapshot(id, facility_id),
  FOREIGN KEY (source_charge_id, facility_id) REFERENCES billing.charge(id, facility_id),
  CHECK (patient_amount = gross_amount - vat_exempt_amount - discount_amount - assistance_amount - philhealth_amount)
);

CREATE TABLE billing.soa_allocation_snapshot (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  soa_id uuid NOT NULL,
  soa_line_id uuid,
  allocation_type varchar(30) NOT NULL CHECK (allocation_type IN ('VAT_EXEMPT','SC_PWD','PCSO','DSWD','DOH','HMO','OTHER_ASSISTANCE','PHILHEALTH_FIRST','PHILHEALTH_SECOND')),
  section_allocation varchar(30) CHECK (section_allocation IN ('HCI','PROFESSIONAL_FEE')),
  program_or_payer varchar(120) NOT NULL,
  source_reference varchar(120),
  amount numeric(14,2) NOT NULL CHECK (amount > 0),
  authorization_snapshot jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (soa_id, facility_id) REFERENCES billing.soa_snapshot(id, facility_id),
  FOREIGN KEY (soa_line_id, facility_id) REFERENCES billing.soa_line_snapshot(id, facility_id)
);

CREATE TABLE billing.soa_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL,
  soa_id uuid NOT NULL,
  event_type varchar(30) NOT NULL CHECK (event_type IN ('created','finalized','printed','reprinted','superseded','voided')),
  reason text,
  actor_id uuid NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  correlation_id uuid NOT NULL,
  FOREIGN KEY (soa_id, facility_id) REFERENCES billing.soa_snapshot(id, facility_id),
  FOREIGN KEY (actor_id, facility_id) REFERENCES platform.app_user(id, facility_id)
);

CREATE INDEX ix_soa_patient ON billing.soa_snapshot(facility_id, patient_id, created_at DESC);
CREATE INDEX ix_soa_encounter ON billing.soa_snapshot(facility_id, encounter_id);
CREATE INDEX ix_soa_line ON billing.soa_line_snapshot(facility_id, soa_id, display_order);

INSERT INTO platform.permission(code,resource,action) VALUES
  ('billing.soa.create','statement_of_account','create'),
  ('billing.soa.read','statement_of_account','read'),
  ('billing.soa.finalize','statement_of_account','finalize'),
  ('billing.soa.print','statement_of_account','print'),
  ('billing.soa.adjust','statement_of_account','adjust')
ON CONFLICT(code) DO NOTHING;

COMMIT;
