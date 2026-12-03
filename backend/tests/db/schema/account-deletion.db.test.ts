import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import {
  insertActiveTrustedContact,
  insertAdminActivityLog,
  insertConsent,
  insertEmergencyAlert,
  insertEvidence,
  insertIncident,
  insertIncidentShare,
  insertJourney,
  insertProfileBackup,
  insertRiskEvent,
  insertSecurityLog,
  insertUser,
  insertVoiceSession,
  TEXT_DETAIL,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const countsRow = z.object({
  users: z.coerce.number(),
  consents: z.coerce.number(),
  trusted_contacts: z.coerce.number(),
  journeys: z.coerce.number(),
  risk_events: z.coerce.number(),
  incidents: z.coerce.number(),
  evidence: z.coerce.number(),
  incident_shares: z.coerce.number(),
  emergency_alerts: z.coerce.number(),
  voice_sessions: z.coerce.number(),
  learned_profile_backups: z.coerce.number(),
  security_logs: z.coerce.number(),
  admin_activity_logs: z.coerce.number(),
});

describe('deleting an account', () => {
  const database = useTestDatabase();

  function countRows(): Promise<z.output<typeof countsRow> | undefined> {
    return database.one(
      sql`SELECT
        (SELECT count(*) FROM users) AS users,
        (SELECT count(*) FROM consents) AS consents,
        (SELECT count(*) FROM trusted_contacts) AS trusted_contacts,
        (SELECT count(*) FROM journeys) AS journeys,
        (SELECT count(*) FROM risk_events) AS risk_events,
        (SELECT count(*) FROM incidents) AS incidents,
        (SELECT count(*) FROM evidence) AS evidence,
        (SELECT count(*) FROM incident_shares) AS incident_shares,
        (SELECT count(*) FROM emergency_alerts) AS emergency_alerts,
        (SELECT count(*) FROM voice_sessions) AS voice_sessions,
        (SELECT count(*) FROM learned_profile_backups) AS learned_profile_backups,
        (SELECT count(*) FROM security_logs) AS security_logs,
        (SELECT count(*) FROM admin_activity_logs) AS admin_activity_logs`,
      countsRow,
    );
  }

  it("API-29 removes all of the user's data but keeps the logs for the 90-day cleanup", async () => {
    const user = await insertUser(database);
    await insertConsent(database, user.id);
    await insertProfileBackup(database, user.id);
    const contact = await insertActiveTrustedContact(database, user.id);
    const journey = await insertJourney(database, user.id);
    const incident = await insertIncident(database, user.id);
    await insertRiskEvent(database, user.id, {
      reason: 'route_deviation',
      journey_id: journey.id,
      incident_id: incident.id,
      outcome: 'no_response',
    });
    await insertEvidence(database, incident.id);
    await insertEvidence(database, incident.id, TEXT_DETAIL);
    await insertIncidentShare(database, incident.id, contact.id);
    await insertEmergencyAlert(database, incident.id, contact.id);
    await insertVoiceSession(database, incident.id, user.id);
    await insertSecurityLog(database, { user_id: user.id });
    await insertAdminActivityLog(database, { target_user_id: user.id });

    await database.execute(sql`DELETE FROM users WHERE id = ${user.id}`);

    // Only the trusted contact's own user account is left.
    expect(await countRows()).toEqual({
      users: 1,
      consents: 0,
      trusted_contacts: 0,
      journeys: 0,
      risk_events: 0,
      incidents: 0,
      evidence: 0,
      incident_shares: 0,
      emergency_alerts: 0,
      voice_sessions: 0,
      learned_profile_backups: 0,
      security_logs: 1,
      admin_activity_logs: 1,
    });
  });

  it('API-29 removes the trusted-contact links of a deleted contact', async () => {
    const owner = await insertUser(database);
    const contact = await insertActiveTrustedContact(database, owner.id);

    await database.execute(
      sql`DELETE FROM users WHERE id = ${contact.contact_user_id ?? 'missing contact user'}`,
    );

    expect(await countRows()).toMatchObject({ users: 1, trusted_contacts: 0 });
  });
});
