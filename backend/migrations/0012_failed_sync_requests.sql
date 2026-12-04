-- Up Migration

-- One row per sync request that failed (API-31 "failed sync requests", DECISIONS B-4 and
-- D-020): a PUT from the app that the backend answered with a 4xx or 5xx status. Only the
-- time is kept: no user, path or body, so the admin statistics stay totals only (PRV-1).
CREATE TABLE failed_sync_requests (
  id        uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  failed_at timestamptz NOT NULL DEFAULT now()
);

-- Totals over a period (API-31).
CREATE INDEX failed_sync_requests_failed_at_index ON failed_sync_requests (failed_at);

-- Down Migration

DROP TABLE failed_sync_requests;
