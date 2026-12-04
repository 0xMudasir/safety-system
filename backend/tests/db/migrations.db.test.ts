import { readdirSync } from 'node:fs';
import { describe, expect, inject, it } from 'vitest';
import { z } from 'zod';
import { ALL_MIGRATIONS, runMigrations } from '../../src/db/migrations.ts';
import { sql } from '../../src/db/sql.ts';
import { RecordingLogger } from '../support/recording-logger.ts';
import { useTestDatabase } from '../support/database/use-test-database.ts';

/** Every server-side table of SRS 4.4 (development plan B2), and the API-31 failed sync count (D-020). */
const SERVER_TABLES = [
  'admin_activity_logs',
  'consents',
  'emergency_alerts',
  'evidence',
  'failed_sync_requests',
  'incident_shares',
  'incidents',
  'journeys',
  'learned_profile_backups',
  'risk_events',
  'security_logs',
  'system_defaults',
  'trusted_contacts',
  'users',
  'voice_sessions',
];

/** The indexes SRS 4.4 asks for, besides primary keys. */
const REQUIRED_INDEXES = [
  'users_email_unique',
  'trusted_contacts_owner_phone_number_unique',
  'trusted_contacts_invite_code_unique',
  'trusted_contacts_contact_user_id_index',
  'journeys_user_id_started_at_index',
  'incidents_user_id_started_at_index',
  'evidence_incident_id_index',
  'incident_shares_trusted_contact_id_index',
  'risk_events_user_id_index',
  'risk_events_journey_id_index',
  'risk_events_incident_id_index',
  'emergency_alerts_incident_id_index',
  'emergency_alerts_trusted_contact_id_index',
  'emergency_alerts_status_index',
  'voice_sessions_incident_id_index',
  'voice_sessions_started_by_index',
  'security_logs_occurred_at_index',
  'admin_activity_logs_performed_at_index',
  'failed_sync_requests_failed_at_index',
];

/** The migration files in backend/migrations. */
const MIGRATION_FILES = readdirSync(new URL('../../migrations', import.meta.url)).filter((file) =>
  file.endsWith('.sql'),
);

const nameRow = z.object({ name: z.string() });

describe('migrations', () => {
  const database = useTestDatabase();
  const databaseUrl = inject('testDatabaseUrl');
  const logger = new RecordingLogger();

  async function tableNames(): Promise<string[]> {
    const rows = await database.many(
      sql`SELECT table_name AS name FROM information_schema.tables
          WHERE table_schema = 'public' AND table_name <> 'pgmigrations'
          ORDER BY table_name`,
      nameRow,
    );
    return rows.map((row) => row.name);
  }

  it('SRS 4.4 creates every server-side table and the required indexes', async () => {
    expect(await tableNames()).toEqual(SERVER_TABLES);

    const indexes = await database.many(
      sql`SELECT indexname AS name FROM pg_indexes WHERE schemaname = 'public'`,
      nameRow,
    );
    expect(indexes.map((row) => row.name)).toEqual(expect.arrayContaining(REQUIRED_INDEXES));
  });

  it('reverts every migration and applies them again (npm run migrate:down / migrate)', async () => {
    const reverted = await runMigrations({
      databaseUrl,
      direction: 'down',
      count: ALL_MIGRATIONS,
      logger,
    });
    expect(reverted).toHaveLength(MIGRATION_FILES.length);
    expect(await tableNames()).toEqual([]);

    const applied = await runMigrations({ databaseUrl, direction: 'up', logger });
    expect(applied).toEqual(reverted.toReversed());
    expect(await tableNames()).toEqual(SERVER_TABLES);
  });
});
