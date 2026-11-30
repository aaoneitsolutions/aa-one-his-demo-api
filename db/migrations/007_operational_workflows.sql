BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('007','patient search duplicate review encounter and QMS transitions') ON CONFLICT DO NOTHING;
ALTER TABLE patient.duplicate_case ADD COLUMN IF NOT EXISTS resolved_by uuid REFERENCES platform.app_user(id);
ALTER TABLE patient.duplicate_case ADD COLUMN IF NOT EXISTS resolution_code varchar(40);
CREATE TABLE encounter.encounter_status_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), encounter_id uuid NOT NULL,
 from_status varchar(20) NOT NULL, to_status varchar(20) NOT NULL, reason text, changed_by uuid NOT NULL,
 changed_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(encounter_id,facility_id) REFERENCES encounter.encounter(id,facility_id)
);
CREATE INDEX ix_encounter_status_history ON encounter.encounter_status_event(encounter_id,changed_at);
CREATE TABLE encounter.queue_status_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), ticket_id uuid NOT NULL REFERENCES encounter.queue_ticket(id),
 queue_entry_id uuid REFERENCES encounter.queue_entry(id), action varchar(30) NOT NULL,
 from_status varchar(20) NOT NULL, to_status varchar(20) NOT NULL, from_service_code varchar(40), to_service_code varchar(40),
 counter_location_id uuid, reason text, changed_by uuid NOT NULL, changed_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(counter_location_id,facility_id) REFERENCES platform.location(id,facility_id)
);
CREATE INDEX ix_queue_status_history ON encounter.queue_status_event(ticket_id,changed_at);
INSERT INTO platform.permission(code,resource,action) VALUES
('patient.search','patient','read'),('patient.duplicate.review','duplicate_case','update'),
('encounter.transition','encounter','update'),('qms.ticket.manage','queue_ticket','update') ON CONFLICT(code) DO NOTHING;
COMMIT;
