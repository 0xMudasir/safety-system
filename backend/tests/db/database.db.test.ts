import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../src/db/sql.ts';
import { insertConsent, insertUser } from '../support/database/fixtures.ts';
import { useTestDatabase } from '../support/database/use-test-database.ts';

const userNameRow = z.object({ name: z.string() });
const countRow = z.object({ count: z.coerce.number() });

describe('PostgresDatabase', () => {
  const database = useTestDatabase();

  async function countRows(table: 'users' | 'consents'): Promise<number> {
    const query =
      table === 'users'
        ? sql`SELECT count(*) AS count FROM users`
        : sql`SELECT count(*) AS count FROM consents`;
    const row = await database.one(query, countRow);
    return row?.count ?? 0;
  }

  it('SED-8 stores SQL inside a value as plain text', async () => {
    const injection = "Robert'); DROP TABLE users; --";
    const user = await insertUser(database, { name: injection });

    const row = await database.one(sql`SELECT name FROM users WHERE id = ${user.id}`, userNameRow);

    expect(row).toEqual({ name: injection });
    expect(await countRows('users')).toBe(1);
  });

  it('SRS 4.4 commits every write of a transaction together', async () => {
    await database.transaction(async (transaction) => {
      const user = await insertUser(transaction);
      await insertConsent(transaction, user.id);
    });

    expect(await countRows('users')).toBe(1);
    expect(await countRows('consents')).toBe(1);
  });

  it('SRS 4.4 rolls back every write of a transaction when it fails, and rethrows', async () => {
    const failure = new Error('second write failed');

    const transaction = database.transaction(async (runner) => {
      const user = await insertUser(runner);
      await insertConsent(runner, user.id);
      throw failure;
    });

    await expect(transaction).rejects.toBe(failure);
    expect(await countRows('users')).toBe(0);
    expect(await countRows('consents')).toBe(0);
  });

  it('returns undefined from one() when no row matches', async () => {
    const row = await database.one(
      sql`SELECT name FROM users WHERE id = ${'no-such-user'}`,
      userNameRow,
    );

    expect(row).toBeUndefined();
  });

  it('throws from one() when more than one row matches', async () => {
    await insertUser(database);
    await insertUser(database);

    await expect(database.one(sql`SELECT name FROM users`, userNameRow)).rejects.toThrow(
      'Expected at most one row',
    );
  });

  it('parses every row with the schema and fails loudly on a mismatch', async () => {
    await insertUser(database, { name: 'First' });
    await insertUser(database, { name: 'Second' });

    const rows = await database.many(sql`SELECT name FROM users ORDER BY name`, userNameRow);
    expect(rows).toEqual([{ name: 'First' }, { name: 'Second' }]);

    const wrongSchema = z.object({ name: z.number() });
    await expect(database.many(sql`SELECT name FROM users`, wrongSchema)).rejects.toThrow(
      z.ZodError,
    );
  });

  it('returns the number of changed rows from execute()', async () => {
    await insertUser(database);
    await insertUser(database);

    const changed = await database.execute(
      sql`UPDATE users SET account_status = ${'suspended'} WHERE account_status = ${'active'}`,
    );

    expect(changed).toBe(2);
  });
});
