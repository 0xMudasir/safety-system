-- Up Migration

-- A situation that required a safety check, and its outcome (SRS 4.4 RiskEvent, FR-5,
-- FR-19). responded_at is set exactly when the user answered (safe or help);
-- no_response means the countdown ran out. Route deviations and journey delays always
-- belong to a journey.
CREATE TABLE risk_events (
  id           uuid        PRIMARY KEY,
  user_id      text        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  journey_id   uuid        REFERENCES journeys (id) ON DELETE CASCADE,
  incident_id  uuid        REFERENCES incidents (id) ON DELETE CASCADE,
  reason       text        NOT NULL,
  occurred_at  timestamptz NOT NULL,
  outcome      text        NOT NULL,
  responded_at timestamptz,
  CONSTRAINT risk_events_reason_check
    CHECK (reason IN ('risk_threshold', 'route_deviation', 'journey_delay')),
  CONSTRAINT risk_events_outcome_check
    CHECK (outcome IN ('pending', 'safe', 'help', 'no_response')),
  CONSTRAINT risk_events_journey_reason_has_journey
    CHECK (reason NOT IN ('route_deviation', 'journey_delay') OR journey_id IS NOT NULL),
  CONSTRAINT risk_events_responded_at_when_answered
    CHECK ((outcome IN ('safe', 'help')) = (responded_at IS NOT NULL)),
  CONSTRAINT risk_events_responded_after_occurred CHECK (responded_at >= occurred_at)
);

CREATE INDEX risk_events_user_id_index ON risk_events (user_id);
CREATE INDEX risk_events_journey_id_index ON risk_events (journey_id);
CREATE INDEX risk_events_incident_id_index ON risk_events (incident_id);

-- Down Migration

DROP TABLE risk_events;
