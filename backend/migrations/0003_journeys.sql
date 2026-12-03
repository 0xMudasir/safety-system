-- Up Migration

-- The summary of one monitored journey (SRS 4.4 Journey, FR-21). The planned route and
-- the location trail stay on the phone and are never sent to the server.
CREATE TABLE journeys (
  id                    uuid             PRIMARY KEY,
  user_id               text             NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  destination_name      text             NOT NULL,
  destination_latitude  double precision NOT NULL,
  destination_longitude double precision NOT NULL,
  started_at            timestamptz      NOT NULL,
  ended_at              timestamptz,
  status                text             NOT NULL,
  CONSTRAINT journeys_destination_name_not_blank CHECK (destination_name ~ '[^[:space:]]'),
  CONSTRAINT journeys_destination_latitude_range CHECK (destination_latitude BETWEEN -90 AND 90),
  CONSTRAINT journeys_destination_longitude_range
    CHECK (destination_longitude BETWEEN -180 AND 180),
  CONSTRAINT journeys_status_check CHECK (status IN ('active', 'ended')),
  CONSTRAINT journeys_ended_at_when_ended CHECK ((status = 'ended') = (ended_at IS NOT NULL)),
  CONSTRAINT journeys_ended_after_started CHECK (ended_at >= started_at)
);

-- Newest-first journey lists; also serves the user_id foreign key.
CREATE INDEX journeys_user_id_started_at_index ON journeys (user_id, started_at DESC);

-- Down Migration

DROP TABLE journeys;
