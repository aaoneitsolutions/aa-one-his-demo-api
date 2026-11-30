BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('005','core API support and idempotency') ON CONFLICT DO NOTHING;
CREATE TABLE platform.idempotency_record (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  facility_id uuid NOT NULL REFERENCES platform.facility(id),
  idempotency_key uuid NOT NULL,
  operation varchar(120) NOT NULL,
  request_hash char(64) NOT NULL,
  resource_type varchar(100),
  resource_id uuid,
  response_status integer,
  response_body jsonb,
  state varchar(20) NOT NULL DEFAULT 'processing' CHECK(state IN ('processing','completed','failed')),
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '24 hours'),
  UNIQUE(facility_id,operation,idempotency_key)
);
CREATE INDEX ix_idempotency_expiry ON platform.idempotency_record(expires_at);
INSERT INTO platform.permission(code,resource,action) VALUES
('facility.read','facility','read'),('patient.register','patient','create'),('encounter.create','encounter','create'),
('qms.ticket.issue','queue_ticket','create'),('qms.ticket.link','queue_ticket','update') ON CONFLICT(code) DO NOTHING;
COMMIT;
