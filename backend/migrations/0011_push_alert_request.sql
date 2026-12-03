-- Up Migration

-- The phone's ID of the request (API-18 alertId) that last tried a push alert, so a resent
-- request never sends it again. The server sends push alerts; the phone sends SMS alerts
-- and only syncs their status (API-19), so only push alerts have one (DECISIONS D-017).
ALTER TABLE emergency_alerts ADD COLUMN alert_id uuid;

ALTER TABLE emergency_alerts ADD CONSTRAINT emergency_alerts_alert_id_only_for_push
  CHECK ((channel = 'push') = (alert_id IS NOT NULL));

-- One push alert to each trusted contact for an incident; a retry updates it (FR-25, FR-27).
CREATE UNIQUE INDEX emergency_alerts_one_push_per_contact_index
  ON emergency_alerts (incident_id, trusted_contact_id) WHERE channel = 'push';

-- Down Migration

DROP INDEX emergency_alerts_one_push_per_contact_index;
ALTER TABLE emergency_alerts DROP CONSTRAINT emergency_alerts_alert_id_only_for_push;
ALTER TABLE emergency_alerts DROP COLUMN alert_id;
