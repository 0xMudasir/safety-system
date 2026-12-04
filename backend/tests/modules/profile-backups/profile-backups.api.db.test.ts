import { randomBytes } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { createUserRouters } from '../../../src/container.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { buildTestServices } from '../../support/build-test-services.ts';
import { insertConsent, insertProfileBackup, insertUser } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const PROFILE_BACKUP = '/api/v1/me/profile-backup';
const AUTHORIZATION = `Bearer ${TestToken.USER}`;
const MAX_CIPHERTEXT_BYTES = 64 * 1024;

/** What the phone sends: the profile it encrypted, and the salt of the key (A5.12). */
const CIPHERTEXT = randomBytes(300);
const SALT = randomBytes(16);
const BACKUP = {
  backupCiphertext: CIPHERTEXT.toString('base64'),
  keyDerivationSalt: SALT.toString('base64'),
};

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let securityEvents: TestApp['securityEvents'];

/** The real services on the test database; Firebase is faked. */
beforeEach(async () => {
  const services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  });
  app = testApp.app;
  securityEvents = testApp.securityEvents;
  await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email });
});

function putBackup(body: object): request.Test {
  return request(app).put(PROFILE_BACKUP).set('Authorization', AUTHORIZATION).send(body);
}

function getBackup(): request.Test {
  return request(app).get(PROFILE_BACKUP).set('Authorization', AUTHORIZATION);
}

function deleteBackup(): request.Test {
  return request(app).delete(PROFILE_BACKUP).set('Authorization', AUTHORIZATION);
}

function turnBackupOn(): Promise<void> {
  return insertConsent(database, TEST_USER.userId, { profile_backup_enabled: true });
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

const storedRow = z.object({
  user_id: z.string(),
  backup_ciphertext: z.instanceof(Buffer),
  key_derivation_salt: z.instanceof(Buffer),
});

function storedBackups(): Promise<z.output<typeof storedRow>[]> {
  return database.many(
    sql`SELECT user_id, backup_ciphertext, key_derivation_salt FROM learned_profile_backups`,
    storedRow,
  );
}

/** Base64 of `length` bytes. */
function base64OfBytes(length: number): string {
  return Buffer.alloc(length, 7).toString('base64');
}

describe('API-24 PUT /me/profile-backup', () => {
  it('API-24 FR-58 stores the encrypted backup while backup is on (200 {updatedAt})', async () => {
    await turnBackupOn();

    const response = await putBackup(BACKUP);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ updatedAt: expect.stringMatching(/Z$/) as unknown });
    expect(await storedBackups()).toEqual([
      { user_id: TEST_USER.userId, backup_ciphertext: CIPHERTEXT, key_derivation_salt: SALT },
    ]);
  });

  it('FR-58 replaces the backup when the profile changes, keeping one per user', async () => {
    await turnBackupOn();
    const first = await putBackup(BACKUP);
    const newer = { backupCiphertext: base64OfBytes(40), keyDerivationSalt: base64OfBytes(16) };

    const response = await putBackup(newer);

    expect(response.status).toBe(200);
    const updatedAt = (response.body as { updatedAt: string }).updatedAt;
    expect(Date.parse(updatedAt)).toBeGreaterThanOrEqual(
      Date.parse((first.body as { updatedAt: string }).updatedAt),
    );
    expect(await storedBackups()).toEqual([
      {
        user_id: TEST_USER.userId,
        backup_ciphertext: Buffer.alloc(40, 7),
        key_derivation_salt: Buffer.alloc(16, 7),
      },
    ]);
  });

  it('API-24 BR-19 refuses an upload while backup is off (403), stores nothing and logs it once', async () => {
    await insertConsent(database, TEST_USER.userId, { profile_backup_enabled: false });

    const response = await putBackup(BACKUP);

    expect(response.status).toBe(403);
    expect(errorOf(response)).toEqual({
      code: 'FORBIDDEN',
      message: 'The learned-profile backup is turned off. Turn it on first (PUT /me/consent).',
    });
    expect(await storedBackups()).toEqual([]);
    expect(securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: TEST_USER.userId, endpoint: `PUT ${PROFILE_BACKUP}` },
    ]);
  });

  it('BR-19 refuses an upload before the user has given consent (403)', async () => {
    const response = await putBackup(BACKUP);

    expect(response.status).toBe(403);
    expect(await storedBackups()).toEqual([]);
  });

  it('API-24 accepts a backup of the largest size (64 KiB)', async () => {
    await turnBackupOn();

    const response = await putBackup({
      ...BACKUP,
      backupCiphertext: base64OfBytes(MAX_CIPHERTEXT_BYTES),
    });

    expect(response.status).toBe(200);
  });

  it('PRV-4 keeps only the ciphertext and the salt, even if a passphrase is sent by mistake', async () => {
    await turnBackupOn();

    await putBackup({ ...BACKUP, passphrase: 'correct horse battery staple' });
    const response = await getBackup();

    expect(response.body).toEqual(BACKUP);
    expect(response.text).not.toContain('correct horse');
  });

  it.each([
    ['backupCiphertext', 'not base64!'],
    ['backupCiphertext', 'q83v7w-_'],
    ['backupCiphertext', ''],
    ['backupCiphertext', base64OfBytes(MAX_CIPHERTEXT_BYTES + 1)],
    ['backupCiphertext', undefined],
    ['backupCiphertext', 12345],
    ['keyDerivationSalt', base64OfBytes(15)],
    ['keyDerivationSalt', base64OfBytes(65)],
    ['keyDerivationSalt', undefined],
  ])('API-24 refuses %s = %s (400) and stores nothing', async (field, value) => {
    await turnBackupOn();

    const response = await putBackup(withField(BACKUP, field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
    expect(await storedBackups()).toEqual([]);
  });
});

describe('API-25 GET /me/profile-backup', () => {
  it('API-25 FR-58 returns the backup exactly as the phone uploaded it, to restore on a new phone (200)', async () => {
    await turnBackupOn();
    await putBackup(BACKUP);

    const response = await getBackup();

    expect(response.status).toBe(200);
    expect(response.body).toEqual(BACKUP);
  });

  it('API-25 refuses when there is no backup (404)', async () => {
    const response = await getBackup();

    expect(response.status).toBe(404);
    expect(errorOf(response)).toEqual({
      code: 'NOT_FOUND',
      message: 'There is no learned-profile backup.',
    });
  });

  it("BR-11 never returns another user's backup", async () => {
    await insertProfileBackup(database, (await insertUser(database)).id);

    const response = await getBackup();

    expect(response.status).toBe(404);
  });
});

describe('API-26 DELETE /me/profile-backup', () => {
  it('API-26 FR-58 deletes the server copy when backup is turned off (204)', async () => {
    await insertProfileBackup(database, TEST_USER.userId);

    const response = await deleteBackup();

    expect(response.status).toBe(204);
    expect(response.text).toBe('');
    expect(await storedBackups()).toEqual([]);
    expect((await getBackup()).status).toBe(404);
  });

  it('API-26 succeeds when there is no backup, so a resent request does no harm (204)', async () => {
    const response = await deleteBackup();

    expect(response.status).toBe(204);
  });

  it("BR-11 deletes only the signed-in user's backup", async () => {
    const other = await insertUser(database);
    await insertProfileBackup(database, other.id);
    await insertProfileBackup(database, TEST_USER.userId);

    await deleteBackup();

    expect((await storedBackups()).map((backup) => backup.user_id)).toEqual([other.id]);
  });
});

describe('API-24 to API-26 need a signed-in user', () => {
  it.each(['put', 'get', 'delete'] as const)(
    'SEC-1 refuses %s without a token (401)',
    async (method) => {
      const response = await request(app)[method](PROFILE_BACKUP).send(BACKUP);

      expect(response.status).toBe(401);
    },
  );
});
