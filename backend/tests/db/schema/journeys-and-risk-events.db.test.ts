import { describe, expect, it } from 'vitest';
import {
  EARLIER,
  insertIncident,
  insertJourney,
  insertRiskEvent,
  insertUser,
  LATER,
  type JourneyRow,
  type RiskEventRow,
} from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

describe('journeys and risk_events tables', () => {
  const database = useTestDatabase();

  it('FR-21 stores an active and an ended journey summary', async () => {
    const user = await insertUser(database);

    await expect(insertJourney(database, user.id)).resolves.toBeDefined();
    await expect(
      insertJourney(database, user.id, { status: 'ended', ended_at: LATER }),
    ).resolves.toBeDefined();
  });

  it.each<[string, Partial<JourneyRow>, string]>([
    ['a blank destination name', { destination_name: '' }, 'journeys_destination_name_not_blank'],
    [
      'a latitude beyond 90 degrees',
      { destination_latitude: 90.5 },
      'journeys_destination_latitude_range',
    ],
    [
      'a longitude beyond 180 degrees',
      { destination_longitude: -180.5 },
      'journeys_destination_longitude_range',
    ],
    ['an unknown status', { status: 'paused' }, 'journeys_status_check'],
    ['an ended journey without an end time', { status: 'ended' }, 'journeys_ended_at_when_ended'],
    ['an active journey with an end time', { ended_at: LATER }, 'journeys_ended_at_when_ended'],
    [
      'an end time before the start',
      { status: 'ended', ended_at: EARLIER },
      'journeys_ended_after_started',
    ],
  ])('FR-21 rejects %s', async (_description, overrides, constraint) => {
    const user = await insertUser(database);

    await expect(insertJourney(database, user.id, overrides)).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint,
    });
  });

  it('BR-13 stores a journey ID generated on the phone only once', async () => {
    const user = await insertUser(database);
    const journey = await insertJourney(database, user.id);

    await expect(insertJourney(database, user.id, { id: journey.id })).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'journeys_pkey',
    });
  });

  it('FR-5 stores each safety-check outcome with its reason', async () => {
    const user = await insertUser(database);
    const journey = await insertJourney(database, user.id);
    const incident = await insertIncident(database, user.id, { trigger: 'safety_check' });

    await expect(insertRiskEvent(database, user.id)).resolves.toBeDefined();
    await expect(
      insertRiskEvent(database, user.id, {
        reason: 'route_deviation',
        journey_id: journey.id,
        outcome: 'safe',
        responded_at: LATER,
      }),
    ).resolves.toBeDefined();
    await expect(
      insertRiskEvent(database, user.id, {
        reason: 'journey_delay',
        journey_id: journey.id,
        incident_id: incident.id,
        outcome: 'no_response',
      }),
    ).resolves.toBeDefined();
  });

  it.each<[string, Partial<RiskEventRow>, string]>([
    ['an unknown reason', { reason: 'manual_sos' }, 'risk_events_reason_check'],
    ['an unknown outcome', { outcome: 'ignored' }, 'risk_events_outcome_check'],
    [
      'a route deviation without its journey',
      { reason: 'route_deviation' },
      'risk_events_journey_reason_has_journey',
    ],
    [
      'a journey delay without its journey',
      { reason: 'journey_delay' },
      'risk_events_journey_reason_has_journey',
    ],
    [
      'an answer without a response time',
      { outcome: 'help' },
      'risk_events_responded_at_when_answered',
    ],
    [
      'a response time while still pending',
      { responded_at: LATER },
      'risk_events_responded_at_when_answered',
    ],
    [
      'a response time for no response',
      { outcome: 'no_response', responded_at: LATER },
      'risk_events_responded_at_when_answered',
    ],
    [
      'a response before the check',
      { outcome: 'safe', responded_at: EARLIER },
      'risk_events_responded_after_occurred',
    ],
  ])('FR-5 rejects a risk event with %s', async (_description, overrides, constraint) => {
    const user = await insertUser(database);

    await expect(insertRiskEvent(database, user.id, overrides)).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint,
    });
  });
});
