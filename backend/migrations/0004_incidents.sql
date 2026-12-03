-- Up Migration

-- The record of one emergency (SRS 4.4 Incident). ended_at stays NULL while the
-- emergency is active and is set when the user confirms "I'm safe".
CREATE TABLE incidents (
  id         uuid        PRIMARY KEY,
  user_id    text        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  trigger    text        NOT NULL,
  started_at timestamptz NOT NULL,
  ended_at   timestamptz,
  CONSTRAINT incidents_trigger_check
    CHECK (trigger IN ('manual', 'hardware', 'discreet', 'risk', 'safety_check')),
  CONSTRAINT incidents_ended_after_started CHECK (ended_at >= started_at)
);

-- Newest-first incident lists; also serves the user_id foreign key.
CREATE INDEX incidents_user_id_started_at_index ON incidents (user_id, started_at DESC);

-- Information captured for an incident: a location or a typed detail (SRS 4.4 Evidence,
-- FR-36, FR-38). A location has coordinates and accuracy exactly when a fix was
-- available; a typed detail has non-blank text and nothing else.
CREATE TABLE evidence (
  id                 uuid             PRIMARY KEY,
  incident_id        uuid             NOT NULL REFERENCES incidents (id) ON DELETE CASCADE,
  type               text             NOT NULL,
  latitude           double precision,
  longitude          double precision,
  accuracy_meters    double precision,
  location_available boolean,
  text               text,
  recorded_at        timestamptz      NOT NULL,
  CONSTRAINT evidence_type_check CHECK (type IN ('location', 'text_detail')),
  CONSTRAINT evidence_latitude_range CHECK (latitude BETWEEN -90 AND 90),
  CONSTRAINT evidence_longitude_range CHECK (longitude BETWEEN -180 AND 180),
  CONSTRAINT evidence_accuracy_meters_not_negative CHECK (accuracy_meters >= 0),
  CONSTRAINT evidence_location_fields CHECK (
    type <> 'location'
    OR (
      text IS NULL
      AND location_available IS NOT NULL
      AND CASE
        WHEN location_available
          THEN latitude IS NOT NULL AND longitude IS NOT NULL AND accuracy_meters IS NOT NULL
        ELSE latitude IS NULL AND longitude IS NULL AND accuracy_meters IS NULL
      END
    )
  ),
  CONSTRAINT evidence_text_detail_fields CHECK (
    type <> 'text_detail'
    OR (
      text IS NOT NULL
      AND text ~ '[^[:space:]]'
      AND location_available IS NULL
      AND latitude IS NULL
      AND longitude IS NULL
      AND accuracy_meters IS NULL
    )
  )
);

CREATE INDEX evidence_incident_id_index ON evidence (incident_id);

-- Permission for one trusted contact to see one incident (SRS 4.4 IncidentShare, FR-40).
CREATE TABLE incident_shares (
  incident_id        uuid        NOT NULL REFERENCES incidents (id) ON DELETE CASCADE,
  trusted_contact_id uuid        NOT NULL REFERENCES trusted_contacts (id) ON DELETE CASCADE,
  shared_at          timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT incident_shares_pkey PRIMARY KEY (incident_id, trusted_contact_id)
);

-- incident_id is covered by the leading column of the primary key.
CREATE INDEX incident_shares_trusted_contact_id_index ON incident_shares (trusted_contact_id);

-- Down Migration

DROP TABLE incident_shares;
DROP TABLE evidence;
DROP TABLE incidents;
