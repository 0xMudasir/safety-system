import { randomUUID } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { VoiceSessionOutcome } from '../../../src/modules/voice/voice.model.ts';
import { VoiceSessionsRepository } from '../../../src/modules/voice/voice.repository.ts';
import { insertIncident, insertUser, STARTED_AT } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const repository = new VoiceSessionsRepository(database);

describe('VoiceSessionsRepository.save (BR-13, SED-2)', () => {
  it("SED-2 never overwrites another user's voice session, even if the service check is bypassed", async () => {
    const owner = await insertUser(database);
    const other = await insertUser(database);
    const incidentId = (await insertIncident(database, owner.id)).id;
    const id = randomUUID();
    const session = {
      incidentId,
      startedAt: STARTED_AT,
      endedAt: null,
      outcome: VoiceSessionOutcome.CONNECTED,
    };
    await repository.save(owner.id, id, session);

    const overwrite = await repository.save(other.id, id, {
      ...session,
      outcome: VoiceSessionOutcome.FAILED,
    });

    expect(overwrite).toBeUndefined();
    expect(await repository.findStarterId(id)).toBe(owner.id);
  });
});
