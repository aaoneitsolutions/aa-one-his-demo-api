BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES('036','transactional SOA payment allocation and finalized snapshot immutability') ON CONFLICT DO NOTHING;

CREATE TABLE billing.soa_payment_allocation (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL, soa_id uuid NOT NULL,
 payment_id uuid NOT NULL, amount numeric(14,2) NOT NULL CHECK(amount>0), allocated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(soa_id,facility_id) REFERENCES billing.soa_snapshot(id,facility_id),
 FOREIGN KEY(payment_id,facility_id) REFERENCES billing.payment(id,facility_id), UNIQUE(payment_id,soa_id)
);

CREATE OR REPLACE FUNCTION billing.protect_final_soa() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF OLD.status IN ('final','superseded','void') AND ROW(NEW.*) IS DISTINCT FROM ROW(OLD.*) THEN
  IF NEW.paid_amount<>OLD.paid_amount OR NEW.balance_due<>OLD.balance_due THEN
   IF NEW.patient_id=OLD.patient_id AND NEW.encounter_id=OLD.encounter_id AND NEW.soa_reference=OLD.soa_reference
      AND NEW.version=OLD.version AND NEW.status=OLD.status AND NEW.patient_snapshot=OLD.patient_snapshot
      AND NEW.encounter_snapshot=OLD.encounter_snapshot AND NEW.clinical_snapshot=OLD.clinical_snapshot
      AND NEW.gross_amount=OLD.gross_amount AND NEW.vat_exempt_amount=OLD.vat_exempt_amount
      AND NEW.discount_amount=OLD.discount_amount AND NEW.assistance_amount=OLD.assistance_amount
      AND NEW.philhealth_amount=OLD.philhealth_amount AND NEW.patient_amount=OLD.patient_amount
      AND NEW.finalized_by=OLD.finalized_by AND NEW.finalized_at=OLD.finalized_at AND NEW.created_by=OLD.created_by
   THEN RETURN NEW; END IF;
  END IF;
  RAISE EXCEPTION 'Finalized SOA financial snapshot is immutable';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_protect_final_soa BEFORE UPDATE ON billing.soa_snapshot FOR EACH ROW EXECUTE FUNCTION billing.protect_final_soa();
COMMIT;
