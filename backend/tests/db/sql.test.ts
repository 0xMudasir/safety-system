import { describe, expect, it } from 'vitest';
import { sql } from '../../src/db/sql.ts';

describe('sql template tag', () => {
  it('SED-8 turns every interpolated value into a numbered parameter', () => {
    const userId = "firebase-uid'; DROP TABLE users; --";
    const status = 'active';

    const query = sql`SELECT id FROM users WHERE id = ${userId} AND account_status = ${status}`;

    expect(query.text).toBe('SELECT id FROM users WHERE id = $1 AND account_status = $2');
    expect(query.values).toEqual([userId, status]);
  });

  it('SED-8 leaves a statement without values unchanged', () => {
    const query = sql`SELECT 1`;

    expect(query.text).toBe('SELECT 1');
    expect(query.values).toEqual([]);
  });
});
