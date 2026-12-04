import { describe, expect, it } from 'vitest';
import { DatabaseProbe } from '../../../src/integrations/health/database-probe.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

describe('DatabaseProbe (API-30, AVL-1)', () => {
  it('AVL-1 finds the database up when it answers a query', async () => {
    await expect(new DatabaseProbe(database).check()).resolves.toBeUndefined();
  });
});
