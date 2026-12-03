import { IncomingMessage } from 'node:http';
import { Socket } from 'node:net';
import type { Request } from 'express';
import { describe, expect, it } from 'vitest';
import {
  findSignedInUser,
  getSignedInUser,
  rememberSignedInUser,
} from '../../../src/core/auth/signed-in-user.ts';

function emptyRequest(): Request {
  return new IncomingMessage(new Socket()) as Request;
}

describe('Signed-in user of a request', () => {
  it('SEC-1 returns the account remembered for that request only', () => {
    const request = emptyRequest();
    const user = { id: 'firebase-uid-user', email: 'user@example.com' };

    rememberSignedInUser(request, user);

    expect(getSignedInUser(request)).toEqual(user);
    expect(findSignedInUser(emptyRequest())).toBeUndefined();
  });

  it('SEC-1 throws when a controller asks on a route without requireUser or requireAdmin', () => {
    expect(() => getSignedInUser(emptyRequest())).toThrow(/without requireUser or requireAdmin/);
  });
});
