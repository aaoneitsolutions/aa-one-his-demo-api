BEGIN;
INSERT INTO platform.schema_migration(version,description) VALUES ('009','diagnostic attachment quarantine and release lifecycle') ON CONFLICT DO NOTHING;
ALTER TABLE clinical.result_attachment ADD COLUMN upload_status varchar(20) NOT NULL DEFAULT 'awaiting_upload' CHECK(upload_status IN ('awaiting_upload','uploaded','scanning','available','quarantined'));
ALTER TABLE clinical.result_attachment ADD COLUMN uploaded_object_at timestamptz;
ALTER TABLE clinical.result_attachment ADD COLUMN scanned_at timestamptz;
ALTER TABLE clinical.result_attachment ADD COLUMN scanned_by uuid;
ALTER TABLE clinical.result_attachment ADD COLUMN rejection_reason text;
ALTER TABLE clinical.result_attachment ADD COLUMN object_version varchar(200);
ALTER TABLE clinical.result_attachment ADD CONSTRAINT ck_attachment_release CHECK((upload_status='available' AND scan_status='clean') OR upload_status!='available');
ALTER TABLE clinical.result_attachment ADD CONSTRAINT uq_result_attachment_facility UNIQUE(id,facility_id);
ALTER TABLE clinical.result_attachment ADD CONSTRAINT fk_result_attachment_scanner FOREIGN KEY(scanned_by,facility_id) REFERENCES platform.app_user(id,facility_id);
CREATE TABLE clinical.attachment_event (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), facility_id uuid NOT NULL REFERENCES platform.facility(id), attachment_id uuid NOT NULL,
 event_type varchar(30) NOT NULL CHECK(event_type IN ('registered','uploaded','scan_started','released','quarantined')),
 prior_status varchar(20), new_status varchar(20) NOT NULL, details jsonb NOT NULL DEFAULT '{}'::jsonb,
 actor_id uuid NOT NULL, occurred_at timestamptz NOT NULL DEFAULT now(), correlation_id uuid NOT NULL,
 FOREIGN KEY(attachment_id,facility_id) REFERENCES clinical.result_attachment(id,facility_id),
 FOREIGN KEY(actor_id,facility_id) REFERENCES platform.app_user(id,facility_id)
);
CREATE INDEX ix_attachment_event_history ON clinical.attachment_event(attachment_id,occurred_at);
INSERT INTO platform.permission(code,resource,action) VALUES
 ('diagnostic.result.read','diagnostic_result','read'),('diagnostic.attachment.upload.confirm','result_attachment','update'),
 ('diagnostic.attachment.scan','result_attachment','scan') ON CONFLICT(code) DO NOTHING;
COMMIT;
