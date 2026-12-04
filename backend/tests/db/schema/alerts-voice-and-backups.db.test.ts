import { describe, expect, it } from 'vitest';
import {
  EARLIER,
  insertActiveTrustedContact,
  insertEmergencyAlert,
  insertIncident,
  insertProfileBackup,
  insertUser,
  insertVoiceSession,
  type EmergencyAlertRow,
} from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

describe('emergency_alerts, voice_sessions and learned_profile_backups tables', () => {
  const database = useTestDatabase();

  async function newIncidentWithContact(): Promise<{
    userId: string;
    incidentId: string;
    trustedContactId: string;
  }> {
    const user = await insertUser(database);
    const incident = await insertIncident(database, user.id);
    const contact = await insertActiveTrustedContact(database, user.id);
    return { userId: user.id, incidentId: incident.id, trustedContactId: contact.id };
  }

  it('FR-27 stores every channel and delivery status', async () => {
    for (const channel of ['push', 'sms']) {
      for (const status of ['pending', 'successful', 'failed', 'retrying']) {
        const { incidentId, trustedContactId } = await newIncidentWithContact();
        await expect(
          insertEmergencyAlert(database, incidentId, trustedContactId, { channel, status }),
        ).resolves.toBeDefined();
      }
    }
  });

  it('API-18 keeps one push alert per contact and incident, with the request that tried it', async () => {
    const { incidentId, trustedContactId } = await newIncidentWithContact();
    await insertEmergencyAlert(database, incidentId, trustedContactId);

    await expect(
      insertEmergencyAlert(database, incidentId, trustedContactId),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'emergency_alerts_one_push_per_contact_index',
    });
    await expect(
      insertEmergencyAlert(database, incidentId, trustedContactId, { channel: 'sms' }),
    ).resolves.toBeDefined();
  });

  it.each<[string, Partial<EmergencyAlertRow>]>([
    ['a push alert without its request', { alert_id: null }],
    [
      'an SMS alert with a request',
      { channel: 'sms', alert_id: '00000000-0000-4000-8000-000000000001' },
    ],
  ])('API-18 rejects %s', async (_description, overrides) => {
    const { incidentId, trustedContactId } = await newIncidentWithContact();

    await expect(
      insertEmergencyAlert(database, incidentId, trustedContactId, overrides),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'emergency_alerts_alert_id_only_for_push',
    });
  });

  it.each<[string, Partial<EmergencyAlertRow>, string]>([
    ['an unknown channel', { channel: 'email' }, 'emergency_alerts_channel_check'],
    ['an unknown status', { status: 'delivered' }, 'emergency_alerts_status_check'],
    [
      'a negative attempt count',
      { attempt_count: -1 },
      'emergency_alerts_attempt_count_not_negative',
    ],
  ])('FR-27 rejects an alert with %s', async (_description, overrides, constraint) => {
    const { incidentId, trustedContactId } = await newIncidentWithContact();

    await expect(
      insertEmergencyAlert(database, incidentId, trustedContactId, overrides),
    ).rejects.toMatchObject({ code: PostgresErrorCode.CHECK_VIOLATION, constraint });
  });

  it('PRV-2 stores only a voice session outcome, connected or failed', async () => {
    const { userId, incidentId } = await newIncidentWithContact();

    await expect(insertVoiceSession(database, incidentId, userId)).resolves.toBeDefined();
    await expect(
      insertVoiceSession(database, incidentId, userId, { outcome: 'failed' }),
    ).resolves.toBeDefined();
    await expect(
      insertVoiceSession(database, incidentId, userId, { outcome: 'recorded' }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'voice_sessions_outcome_check',
    });
    await expect(
      insertVoiceSession(database, incidentId, userId, { ended_at: EARLIER }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'voice_sessions_ended_after_started',
    });
  });

  it('FR-58 keeps one encrypted backup per user and rejects an empty one', async () => {
    const user = await insertUser(database);
    await insertProfileBackup(database, user.id);

    await expect(insertProfileBackup(database, user.id)).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'learned_profile_backups_pkey',
    });

    const otherUser = await insertUser(database);
    await expect(
      insertProfileBackup(database, otherUser.id, { backup_ciphertext: Buffer.alloc(0) }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'learned_profile_backups_ciphertext_not_empty',
    });
    await expect(
      insertProfileBackup(database, otherUser.id, { key_derivation_salt: Buffer.alloc(0) }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'learned_profile_backups_salt_not_empty',
    });
  });
});
