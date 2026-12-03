import { describe, expect, it } from 'vitest';
import { assertNewOrOwnedBy, assertOwnedBy } from '../../../src/core/auth/ownership.ts';
import { AppError } from '../../../src/core/errors/app-error.ts';

const USER_ID = 'firebase-uid-owner';
const OTHER_USER_ID = 'firebase-uid-someone-else';

function forbiddenCode(check: () => void): string | undefined {
  try {
    check();
  } catch (error) {
    return error instanceof AppError ? error.code : 'not an AppError';
  }
  return undefined;
}

describe('Ownership checks (SEC-2, SED-2, BR-11)', () => {
  it('BR-11 accepts a record owned by the signed-in user', () => {
    expect(() => {
      assertOwnedBy(USER_ID, USER_ID);
    }).not.toThrow();
  });

  it("SED-2 refuses another user's record with FORBIDDEN", () => {
    expect(
      forbiddenCode(() => {
        assertOwnedBy(OTHER_USER_ID, USER_ID);
      }),
    ).toBe('FORBIDDEN');
  });

  it('BR-13 accepts a new ID during sync, since nobody owns it yet', () => {
    expect(() => {
      assertNewOrOwnedBy(undefined, USER_ID);
    }).not.toThrow();
  });

  it("SED-2 refuses a sync that reuses another user's ID with FORBIDDEN", () => {
    expect(
      forbiddenCode(() => {
        assertNewOrOwnedBy(OTHER_USER_ID, USER_ID);
      }),
    ).toBe('FORBIDDEN');
  });

  it('BR-13 accepts a sync that updates the user’s own record', () => {
    expect(() => {
      assertNewOrOwnedBy(USER_ID, USER_ID);
    }).not.toThrow();
  });
});
