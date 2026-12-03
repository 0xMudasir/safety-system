-- Up Migration

-- System-wide default safety preferences, set by an administrator (SRS 4.4
-- SystemDefaults, BR-2, API-34, API-35). A user's own preference wins over the default.
-- Values are whole numbers stored as text (SRS 4.4); the allowed range of each key is
-- the one in DECISIONS A5, the same as on users. updated_by is NULL for the seeded values.
CREATE TABLE system_defaults (
  key        text        PRIMARY KEY,
  value      text        NOT NULL,
  updated_by text,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT system_defaults_key_check CHECK (
    key IN (
      'safety_check_timeout_seconds',
      'route_deviation_meters',
      'delay_threshold_minutes',
      'low_battery_percent'
    )
  ),
  CONSTRAINT system_defaults_value_in_range CHECK (
    CASE
      WHEN value !~ '^[0-9]{1,6}$' THEN false
      WHEN key = 'safety_check_timeout_seconds' THEN value::integer BETWEEN 15 AND 300
      WHEN key = 'route_deviation_meters' THEN value::integer BETWEEN 50 AND 1000
      WHEN key = 'delay_threshold_minutes' THEN value::integer BETWEEN 5 AND 120
      WHEN key = 'low_battery_percent' THEN value::integer BETWEEN 5 AND 50
      ELSE false
    END
  )
);

-- Default values from DECISIONS A5 (A5.1 to A5.4); 15 % low battery is from FR-46.
INSERT INTO system_defaults (key, value) VALUES
  ('safety_check_timeout_seconds', '60'),
  ('route_deviation_meters', '100'),
  ('delay_threshold_minutes', '10'),
  ('low_battery_percent', '15');

-- Down Migration

DROP TABLE system_defaults;
