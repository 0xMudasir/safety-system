import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import { JourneyStatus } from '../../../src/modules/journeys/journeys.model.ts';
import { JourneysRepository } from '../../../src/modules/journeys/journeys.repository.ts';
import { insertJourney, insertUser, LATER, STARTED_AT } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const repository = new JourneysRepository(database);

describe('JourneysRepository.save (BR-13, SED-2)', () => {
  it("SED-2 never overwrites another user's journey, even if the service check is bypassed", async () => {
    const owner = await insertUser(database);
    const stranger = await insertUser(database);
    const journey = await insertJourney(database, owner.id);

    const overwrite = repository.save(stranger.id, journey.id, {
      destinationName: 'Somewhere else',
      destinationLatitude: 0,
      destinationLongitude: 0,
      startedAt: STARTED_AT,
      endedAt: LATER,
      status: JourneyStatus.ENDED,
    });

    await expect(overwrite).rejects.toThrow('Saving the journey returned no row');
    const stored = await database.one(
      sql`SELECT user_id, destination_name, status FROM journeys WHERE id = ${journey.id}`,
      z.object({ user_id: z.string(), destination_name: z.string(), status: z.string() }),
    );
    expect(stored).toEqual({
      user_id: owner.id,
      destination_name: journey.destination_name,
      status: 'active',
    });
  });
});
