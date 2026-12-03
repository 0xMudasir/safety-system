import { describe, expect, it } from 'vitest';
import {
  EARLIER,
  insertActiveTrustedContact,
  insertEvidence,
  insertIncident,
  insertIncidentShare,
  insertUser,
  LATER,
  TEXT_DETAIL,
  type EvidenceRow,
} from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

describe('incidents, evidence and incident_shares tables', () => {
  const database = useTestDatabase();

  async function newIncidentId(): Promise<string> {
    const user = await insertUser(database);
    const incident = await insertIncident(database, user.id);
    return incident.id;
  }

  it('FR-1 stores an active incident for every trigger and an ended one', async () => {
    const user = await insertUser(database);

    for (const trigger of ['manual', 'hardware', 'discreet', 'risk', 'safety_check']) {
      await expect(insertIncident(database, user.id, { trigger })).resolves.toBeDefined();
    }
    await expect(insertIncident(database, user.id, { ended_at: LATER })).resolves.toBeDefined();
  });

  it('FR-1 rejects an unknown trigger and an end before the start', async () => {
    const user = await insertUser(database);

    await expect(insertIncident(database, user.id, { trigger: 'voice' })).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'incidents_trigger_check',
    });
    await expect(insertIncident(database, user.id, { ended_at: EARLIER })).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'incidents_ended_after_started',
    });
  });

  it('FR-36 stores a location with a fix and a location without one', async () => {
    const incidentId = await newIncidentId();

    await expect(insertEvidence(database, incidentId)).resolves.toBeDefined();
    await expect(
      insertEvidence(database, incidentId, {
        location_available: false,
        latitude: null,
        longitude: null,
        accuracy_meters: null,
      }),
    ).resolves.toBeDefined();
  });

  it('FR-38 stores a typed detail', async () => {
    const incidentId = await newIncidentId();

    await expect(insertEvidence(database, incidentId, TEXT_DETAIL)).resolves.toBeDefined();
  });

  it.each<[string, Partial<EvidenceRow>, string]>([
    ['an unknown evidence type', { type: 'photo' }, 'evidence_type_check'],
    ['a latitude beyond 90 degrees', { latitude: 91 }, 'evidence_latitude_range'],
    ['a longitude beyond 180 degrees', { longitude: 181 }, 'evidence_longitude_range'],
    ['a negative accuracy', { accuracy_meters: -1 }, 'evidence_accuracy_meters_not_negative'],
    ['a fix without coordinates', { latitude: null, longitude: null }, 'evidence_location_fields'],
    ['a fix without accuracy', { accuracy_meters: null }, 'evidence_location_fields'],
    [
      'coordinates when no fix was available',
      { location_available: false },
      'evidence_location_fields',
    ],
    [
      'a location without the availability flag',
      { location_available: null },
      'evidence_location_fields',
    ],
    ['a location with text', { text: 'note' }, 'evidence_location_fields'],
  ])('FR-36 rejects a location with %s', async (_description, overrides, constraint) => {
    const incidentId = await newIncidentId();

    await expect(insertEvidence(database, incidentId, overrides)).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint,
    });
  });

  it.each<[string, Partial<EvidenceRow>]>([
    ['no text', { text: null }],
    ['empty text', { text: '' }],
    ['text of spaces and line breaks only', { text: ' \n\t ' }],
    ['coordinates', { latitude: 33.6844, longitude: 73.0479, accuracy_meters: 5 }],
    ['the location availability flag', { location_available: true }],
  ])('FR-38 rejects a typed detail with %s', async (_description, overrides) => {
    const incidentId = await newIncidentId();

    await expect(
      insertEvidence(database, incidentId, { ...TEXT_DETAIL, ...overrides }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'evidence_text_detail_fields',
    });
  });

  it('FR-40 shares an incident with a trusted contact only once', async () => {
    const owner = await insertUser(database);
    const incident = await insertIncident(database, owner.id);
    const contact = await insertActiveTrustedContact(database, owner.id);
    await insertIncidentShare(database, incident.id, contact.id);

    await expect(insertIncidentShare(database, incident.id, contact.id)).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'incident_shares_pkey',
    });
  });
});
