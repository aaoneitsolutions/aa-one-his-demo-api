BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('047','professional fees and income-share doctor settlement') ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS billing.provider_profile (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  user_id uuid,
  provider_code varchar(40) NOT NULL,
  display_name varchar(200) NOT NULL,
  engagement_type varchar(30) NOT NULL CHECK (engagement_type IN ('hospital_employed','visiting','income_share','external_referral')),
  default_share_percent numeric(5,2) CHECK (default_share_percent BETWEEN 0 AND 100),
  status varchar(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active','inactive')),
  UNIQUE(facility_id,provider_code), UNIQUE(id,facility_id),
  FOREIGN KEY(user_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);

CREATE TABLE IF NOT EXISTS billing.professional_fee (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  provider_id uuid NOT NULL,
  patient_id uuid NOT NULL,
  encounter_id uuid NOT NULL,
  source_charge_id uuid,
  fee_code varchar(40) NOT NULL,
  description varchar(300) NOT NULL,
  gross_amount numeric(14,2) NOT NULL CHECK (gross_amount >= 0),
  philhealth_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (philhealth_amount >= 0),
  hmo_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK (hmo_amount >= 0),
  patient_amount numeric(14,2) NOT NULL CHECK (patient_amount = gross_amount - philhealth_amount - hmo_amount AND patient_amount >= 0),
  provider_share_percent numeric(5,2) NOT NULL CHECK (provider_share_percent BETWEEN 0 AND 100),
  provider_share_amount numeric(14,2) NOT NULL CHECK (provider_share_amount >= 0),
  hospital_share_amount numeric(14,2) NOT NULL CHECK (hospital_share_amount >= 0),
  settlement_status varchar(20) NOT NULL DEFAULT 'unsettled' CHECK (settlement_status IN ('unsettled','approved','paid','void')),
  recorded_by uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(id,facility_id),
  FOREIGN KEY(provider_id,facility_id) REFERENCES billing.provider_profile(id,facility_id),
  FOREIGN KEY(patient_id,facility_id) REFERENCES patient.patient(id,facility_id),
  FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id),
  FOREIGN KEY(source_charge_id,facility_id) REFERENCES billing.charge(id,facility_id),
  FOREIGN KEY(recorded_by,facility_id) REFERENCES platform.app_user(id,facility_id),
  CHECK (round(provider_share_amount + hospital_share_amount,2) = round(patient_amount,2))
);

CREATE TABLE IF NOT EXISTS billing.provider_settlement (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  provider_id uuid NOT NULL,
  period_start date NOT NULL,
  period_end date NOT NULL,
  gross_fee_amount numeric(14,2) NOT NULL CHECK (gross_fee_amount >= 0),
  provider_amount numeric(14,2) NOT NULL CHECK (provider_amount >= 0),
  hospital_amount numeric(14,2) NOT NULL CHECK (hospital_amount >= 0),
  status varchar(20) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','approved','paid','void')),
  prepared_by uuid NOT NULL,
  prepared_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE(facility_id,provider_id,period_start,period_end),
  FOREIGN KEY(provider_id,facility_id) REFERENCES billing.provider_profile(id,facility_id),
  FOREIGN KEY(prepared_by,facility_id) REFERENCES platform.app_user(id,facility_id),
  CHECK (period_end >= period_start),
  CHECK (round(provider_amount + hospital_amount,2) = round(gross_fee_amount,2))
);

CREATE INDEX IF NOT EXISTS ix_professional_fee_encounter ON billing.professional_fee(facility_id,encounter_id);
CREATE INDEX IF NOT EXISTS ix_professional_fee_provider ON billing.professional_fee(facility_id,provider_id,settlement_status);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('billing.professional_fee.read','professional_fee','read'),
 ('billing.professional_fee.manage','professional_fee','manage'),
 ('billing.provider_settlement.read','provider_settlement','read'),
 ('billing.provider_settlement.approve','provider_settlement','approve')
ON CONFLICT(code) DO NOTHING;

DO $$
DECLARE f uuid; u uuid; p1 uuid; p2 uuid; e1 uuid; e2 uuid; v1 uuid; v2 uuid;
BEGIN
 SELECT id INTO f FROM platform.facility WHERE facility_code='DEMO-QZ' LIMIT 1;
 SELECT id INTO u FROM platform.app_user WHERE facility_id=f AND username='demo.admin' LIMIT 1;
 IF f IS NULL OR u IS NULL THEN RAISE EXCEPTION 'Synthetic facility or demo administrator is not ready'; END IF;
 INSERT INTO billing.provider_profile(facility_id,provider_code,display_name,engagement_type,default_share_percent)
 VALUES(f,'DEMO-DR-001','Dr. Andrea Reyes','hospital_employed',0),
       (f,'DEMO-DR-002','Dr. Victor Lim','income_share',70)
 ON CONFLICT(facility_id,provider_code) DO UPDATE SET display_name=EXCLUDED.display_name,engagement_type=EXCLUDED.engagement_type,default_share_percent=EXCLUDED.default_share_percent;
 SELECT id INTO v1 FROM billing.provider_profile WHERE facility_id=f AND provider_code='DEMO-DR-001';
 SELECT id INTO v2 FROM billing.provider_profile WHERE facility_id=f AND provider_code='DEMO-DR-002';
 SELECT id,patient_id INTO e1,p1 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-OPD-2026-0001';
 SELECT id,patient_id INTO e2,p2 FROM encounter.encounter WHERE facility_id=f AND encounter_no='DEMO-IPD-2026-0001';
 INSERT INTO billing.professional_fee(facility_id,provider_id,patient_id,encounter_id,fee_code,description,gross_amount,philhealth_amount,hmo_amount,patient_amount,provider_share_percent,provider_share_amount,hospital_share_amount,recorded_by)
 SELECT f,v1,p1,e1,'PF-OPD','OPD professional fee',800,200,150,450,0,0,450,u
 WHERE NOT EXISTS (SELECT 1 FROM billing.professional_fee WHERE facility_id=f AND encounter_id=e1 AND fee_code='PF-OPD');
 INSERT INTO billing.professional_fee(facility_id,provider_id,patient_id,encounter_id,fee_code,description,gross_amount,philhealth_amount,hmo_amount,patient_amount,provider_share_percent,provider_share_amount,hospital_share_amount,recorded_by)
 SELECT f,v2,p2,e2,'PF-SURG','Surgeon professional fee',30000,13125,5000,11875,70,8312.50,3562.50,u
 WHERE NOT EXISTS (SELECT 1 FROM billing.professional_fee WHERE facility_id=f AND encounter_id=e2 AND fee_code='PF-SURG');
 INSERT INTO billing.provider_settlement(facility_id,provider_id,period_start,period_end,gross_fee_amount,provider_amount,hospital_amount,prepared_by)
 SELECT f,v2,'2026-11-01','2026-11-30',30000,8312.50,21687.50,u
 WHERE NOT EXISTS (SELECT 1 FROM billing.provider_settlement WHERE facility_id=f AND provider_id=v2 AND period_start='2026-11-01');
END $$;
COMMIT;
