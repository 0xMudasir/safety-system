-- Up Migration

-- One alert to one trusted contact for one incident, with its delivery status
-- (SRS 4.4 EmergencyAlert, FR-22, FR-23, FR-27).
CREATE TABLE emergency_alerts (
  id                 uuid        PRIMARY KEY,
  incident_id        uuid        NOT NULL REFERENCES incidents (id) ON DELETE CASCADE,
  trusted_contact_id uuid        NOT NULL REFERENCES trusted_contacts (id) ON DELETE CASCADE,
  channel            text        NOT NULL,
  status             text        NOT NULL,
  attempt_count      integer     NOT NULL DEFAULT 0,
  last_attempt_at    timestamptz,
  failure_reason     text,
  created_at         timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT emergency_alerts_channel_check CHECK (channel IN ('push', 'sms')),
  CONSTRAINT emergency_alerts_status_check
    CHECK (status IN ('pending', 'successful', 'failed', 'retrying')),
  CONSTRAINT emergency_alerts_attempt_count_not_negative CHECK (attempt_count >= 0)
);

CREATE INDEX emergency_alerts_incident_id_index ON emergency_alerts (incident_id);
CREATE INDEX emergency_alerts_trusted_contact_id_index ON emergency_alerts (trusted_contact_id);
-- Finding pending and failed alerts (SRS 4.4 Indexes).
CREATE INDEX emergency_alerts_status_index ON emergency_alerts (status);

-- Down Migration

DROP TABLE emergency_alerts;
