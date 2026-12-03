-- Up Migration

-- The outcome of one SOS voice session, for admin totals. No audio is ever stored
-- (SRS 4.4 VoiceSession, PRV-2). started_by is the user who started it: the safety user
-- or a trusted contact.
CREATE TABLE voice_sessions (
  id          uuid        PRIMARY KEY,
  incident_id uuid        NOT NULL REFERENCES incidents (id) ON DELETE CASCADE,
  started_by  text        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  started_at  timestamptz NOT NULL,
  ended_at    timestamptz,
  outcome     text        NOT NULL,
  CONSTRAINT voice_sessions_outcome_check CHECK (outcome IN ('connected', 'failed')),
  CONSTRAINT voice_sessions_ended_after_started CHECK (ended_at >= started_at)
);

CREATE INDEX voice_sessions_incident_id_index ON voice_sessions (incident_id);
CREATE INDEX voice_sessions_started_by_index ON voice_sessions (started_by);

-- Down Migration

DROP TABLE voice_sessions;
