-- Up Migration

-- Security failures detected by the backend (SRS 4.4 SecurityLog, SEC-8, SED-1 to SED-3).
-- user_id is not a foreign key on purpose: entries outlive a deleted account and are
-- removed by the 90-day cleanup instead (SRS 4.4 Storage and Retention).
CREATE TABLE security_logs (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type  text        NOT NULL,
  user_id     text,
  endpoint    text        NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT security_logs_event_type_check
    CHECK (event_type IN ('invalid_token', 'unauthorized_request')),
  CONSTRAINT security_logs_endpoint_not_blank CHECK (endpoint ~ '[^[:space:]]')
);

-- The 90-day cleanup (SRS 4.4 Indexes).
CREATE INDEX security_logs_occurred_at_index ON security_logs (occurred_at);

-- Every administrator action (SRS 4.4 AdminActivityLog, SED-9). admin_id and
-- target_user_id are not foreign keys, for the same reason as security_logs.user_id.
CREATE TABLE admin_activity_logs (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_id       text        NOT NULL,
  action         text        NOT NULL,
  target_user_id text,
  performed_at   timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT admin_activity_logs_action_not_blank CHECK (action ~ '[^[:space:]]')
);

-- The 90-day cleanup (SRS 4.4 Indexes).
CREATE INDEX admin_activity_logs_performed_at_index ON admin_activity_logs (performed_at);

-- Down Migration

DROP TABLE admin_activity_logs;
DROP TABLE security_logs;
