-- Up Migration

-- A registered person: a safety user, a trusted contact or both (SRS 4.4 User).
-- id is the Firebase UID. A NULL safety preference means "use the system default"
-- from system_defaults (BR-2); allowed ranges are from DECISIONS A5.
CREATE TABLE users (
  id                           text        PRIMARY KEY,
  name                         text        NOT NULL,
  email                        text        NOT NULL,
  phone_number                 text        NOT NULL,
  account_status               text        NOT NULL DEFAULT 'active',
  language                     text        NOT NULL,
  safety_check_timeout_seconds integer,
  route_deviation_meters       integer,
  delay_threshold_minutes      integer,
  low_battery_percent          integer,
  fcm_token                    text,
  platform                     text        NOT NULL,
  app_version                  text        NOT NULL,
  registered_at                timestamptz NOT NULL DEFAULT now(),
  last_active_at               timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT users_id_not_blank CHECK (id ~ '[^[:space:]]'),
  CONSTRAINT users_name_not_blank CHECK (name ~ '[^[:space:]]'),
  CONSTRAINT users_phone_number_e164 CHECK (phone_number ~ '^\+[1-9][0-9]{1,14}$'),
  CONSTRAINT users_account_status_check CHECK (account_status IN ('active', 'suspended')),
  CONSTRAINT users_language_check CHECK (language IN ('en', 'ur')),
  CONSTRAINT users_platform_check CHECK (platform IN ('android', 'ios')),
  CONSTRAINT users_safety_check_timeout_seconds_range
    CHECK (safety_check_timeout_seconds BETWEEN 15 AND 300),
  CONSTRAINT users_route_deviation_meters_range CHECK (route_deviation_meters BETWEEN 50 AND 1000),
  CONSTRAINT users_delay_threshold_minutes_range CHECK (delay_threshold_minutes BETWEEN 5 AND 120),
  CONSTRAINT users_low_battery_percent_range CHECK (low_battery_percent BETWEEN 5 AND 50)
);

-- One account per email address; Firebase treats email addresses case-insensitively.
CREATE UNIQUE INDEX users_email_unique ON users (lower(email));

-- The user's consent record (SRS 4.4 Consent, FR-50, FR-57). Created when onboarding
-- is confirmed.
CREATE TABLE consents (
  user_id                 text        PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  onboarding_confirmed_at timestamptz NOT NULL,
  profile_backup_enabled  boolean     NOT NULL DEFAULT false
);

-- Down Migration

DROP TABLE consents;
DROP TABLE users;
