import request from 'supertest';
import { afterEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import { UsersController } from '../../../src/modules/users/users.controller.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { createUsersRouter } from '../../../src/modules/users/users.routes.ts';
import { UsersService } from '../../../src/modules/users/users.service.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { insertUser } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { RecordingSignInAccounts } from '../../support/recording-sign-in-accounts.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const ME = '/api/v1/me';
const PREFERENCES = '/api/v1/me/preferences';
const CONSENT = '/api/v1/me/consent';
const AUTHORIZATION = `Bearer ${TestToken.USER}`;

/** The seeded system defaults (DECISIONS A5.1 to A5.4). */
const SEEDED_DEFAULTS = {
  safetyCheckTimeoutSeconds: 60,
  routeDeviationMeters: 100,
  delayThresholdMinutes: 10,
  lowBatteryPercent: 15,
};

const VALID_PROFILE = {
  name: 'Ayesha Khan',
  phoneNumber: '+923001234567',
  language: 'ur',
  fcmToken: 'fcm-token-of-the-phone',
  platform: 'android',
  appVersion: '1.0.0',
};

const VALID_PREFERENCES = {
  safetyCheckTimeoutSeconds: 45,
  routeDeviationMeters: 200,
  delayThresholdMinutes: 20,
  lowBatteryPercent: 25,
};

const VALID_CONSENT = {
  onboardingConfirmedAt: '2026-12-03T10:00:00.000Z',
  profileBackupEnabled: true,
};

interface ErrorBody {
  error: { code: string; message: string };
}

/** Firebase Authentication as the users service sees it in the latest test app. */
let signInAccounts = new RecordingSignInAccounts();

function buildUsersTestApp(): TestApp {
  signInAccounts = new RecordingSignInAccounts();
  const usersService = new UsersService(
    new UsersRepository(database),
    new SystemDefaultsService(new SystemDefaultsRepository(database)),
    signInAccounts,
  );
  return buildTestApp({
    userRouters: [createUsersRouter(new UsersController(usersService))],
    accountStanding: usersService,
  });
}

async function registerProfile(app: TestApp['app']): Promise<void> {
  const response = await request(app)
    .put(ME)
    .set('Authorization', AUTHORIZATION)
    .send(VALID_PROFILE);
  expect(response.status).toBe(200);
}

async function getMe(
  app: TestApp['app'],
  authorization = AUTHORIZATION,
): Promise<request.Response> {
  return request(app).get(ME).set('Authorization', authorization);
}

describe('API-02 GET /me', () => {
  it('API-02 answers a user without a profile with profile null, the system defaults and no consent (BR-2)', async () => {
    const { app } = buildUsersTestApp();

    const response = await getMe(app);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ profile: null, preferences: SEEDED_DEFAULTS, consent: null });
  });

  it('API-02 returns the profile without the push token, and the consent once it is saved', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);
    await request(app).put(CONSENT).set('Authorization', AUTHORIZATION).send(VALID_CONSENT);

    const response = await getMe(app);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      profile: {
        id: TEST_USER.userId,
        name: VALID_PROFILE.name,
        email: TEST_USER.email,
        phoneNumber: VALID_PROFILE.phoneNumber,
        language: VALID_PROFILE.language,
        platform: VALID_PROFILE.platform,
        appVersion: VALID_PROFILE.appVersion,
        registeredAt: expect.stringMatching(
          /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/,
        ) as string,
      },
      preferences: SEEDED_DEFAULTS,
      consent: VALID_CONSENT,
    });
    expect(response.text).not.toContain(VALID_PROFILE.fcmToken);
  });

  it('BR-2 uses the user’s own value where set and the system default for the rest', async () => {
    const { app } = buildUsersTestApp();
    await insertUser(database, {
      id: TEST_USER.userId,
      email: TEST_USER.email,
      safety_check_timeout_seconds: 30,
      low_battery_percent: 40,
    });

    const response = await getMe(app);

    expect((response.body as { preferences: unknown }).preferences).toEqual({
      ...SEEDED_DEFAULTS,
      safetyCheckTimeoutSeconds: 30,
      lowBatteryPercent: 40,
    });
  });

  describe('when an admin changes a default', () => {
    afterEach(async () => {
      await database.execute(
        sql`UPDATE system_defaults SET value = '100' WHERE key = 'route_deviation_meters'`,
      );
    });

    it('BR-2 gives the new default to users who kept the default, not to users with their own value', async () => {
      const { app, tokenVerifier } = buildUsersTestApp();
      await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email });
      const ownValueUser = await insertUser(database, { route_deviation_meters: 300 });
      tokenVerifier.accept('test-token-own-value', {
        ...TEST_USER,
        userId: ownValueUser.id,
        email: ownValueUser.email,
      });
      await database.execute(
        sql`UPDATE system_defaults SET value = '250' WHERE key = 'route_deviation_meters'`,
      );

      const keptDefault = await getMe(app);
      const ownValue = await getMe(app, 'Bearer test-token-own-value');

      expect(
        (keptDefault.body as { preferences: { routeDeviationMeters: number } }).preferences
          .routeDeviationMeters,
      ).toBe(250);
      expect(
        (ownValue.body as { preferences: { routeDeviationMeters: number } }).preferences
          .routeDeviationMeters,
      ).toBe(300);
    });
  });

  it('BR-11 returns only the signed-in user’s own profile', async () => {
    const { app, tokenVerifier } = buildUsersTestApp();
    await registerProfile(app);
    const otherUser = await insertUser(database);
    tokenVerifier.accept('test-token-other-user', {
      ...TEST_USER,
      userId: otherUser.id,
      email: otherUser.email,
    });

    const response = await getMe(app, 'Bearer test-token-other-user');

    expect((response.body as { profile: { id: string } }).profile.id).toBe(otherUser.id);
    expect(response.text).not.toContain(VALID_PROFILE.phoneNumber);
  });

  it('SEC-1 API-02 rejects a request without a token (401)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app).get(ME);

    expect(response.status).toBe(401);
  });
});

describe('API-03 PUT /me', () => {
  it('API-03 creates the profile with the email from the token, not from the body (200)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send({ ...VALID_PROFILE, email: 'someone-else@example.com' });

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({
      id: TEST_USER.userId,
      email: TEST_USER.email,
      name: VALID_PROFILE.name,
    });
    expect(response.body).not.toHaveProperty('fcmToken');
    const stored = await database.one(
      sql`SELECT fcm_token, email FROM users WHERE id = ${TEST_USER.userId}`,
      z.object({ fcm_token: z.string().nullable(), email: z.string() }),
    );
    expect(stored).toEqual({ fcm_token: VALID_PROFILE.fcmToken, email: TEST_USER.email });
  });

  it('API-03 updates the profile and device, keeping the registration time and preferences', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);
    await request(app).put(PREFERENCES).set('Authorization', AUTHORIZATION).send(VALID_PREFERENCES);
    const before = (await getMe(app)).body as { profile: { registeredAt: string } };

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send({ ...VALID_PROFILE, name: 'Ayesha K.', platform: 'ios', appVersion: '1.1.0' });

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({
      name: 'Ayesha K.',
      platform: 'ios',
      appVersion: '1.1.0',
      registeredAt: before.profile.registeredAt,
    });
    expect((await getMe(app)).body).toMatchObject({ preferences: VALID_PREFERENCES });
  });

  it('SED-1 API-29 never re-creates a deleted account from a token issued before the deletion (401)', async () => {
    const { app } = buildUsersTestApp();
    await signInAccounts.delete(TEST_USER.userId);

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send(VALID_PROFILE);

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      error: { code: 'UNAUTHENTICATED', message: 'This account no longer exists.' },
    });
    const users = await database.many(sql`SELECT id FROM users`, z.object({ id: z.string() }));
    expect(users).toEqual([]);
  });

  it('API-03 updates a registered profile without asking Firebase whether the account exists', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);
    await signInAccounts.delete(TEST_USER.userId);

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send({ ...VALID_PROFILE, appVersion: '1.1.0' });

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({ appVersion: '1.1.0' });
  });

  describe('when another user signed in on the same phone before (SI-2, D-030)', () => {
    async function storedTokens(): Promise<Record<string, string | null>> {
      const rows = await database.many(
        sql`SELECT id, fcm_token FROM users`,
        z.object({ id: z.string(), fcm_token: z.string().nullable() }),
      );
      return Object.fromEntries(rows.map((row) => [row.id, row.fcm_token]));
    }

    it('SI-2 API-03 the push token moves to the user who registers with it', async () => {
      const { app } = buildUsersTestApp();
      const earlier = await insertUser(database, { fcm_token: VALID_PROFILE.fcmToken });

      await registerProfile(app);

      expect(await storedTokens()).toEqual({
        [earlier.id]: null,
        [TEST_USER.userId]: VALID_PROFILE.fcmToken,
      });
    });

    it('SI-2 API-03 the push token moves to the user who updates their device with it', async () => {
      const { app } = buildUsersTestApp();
      await request(app)
        .put(ME)
        .set('Authorization', AUTHORIZATION)
        .send({ ...VALID_PROFILE, fcmToken: 'token-of-another-phone' });
      const earlier = await insertUser(database, { fcm_token: VALID_PROFILE.fcmToken });

      await registerProfile(app);

      expect(await storedTokens()).toEqual({
        [earlier.id]: null,
        [TEST_USER.userId]: VALID_PROFILE.fcmToken,
      });
    });

    it('SI-2 BR-13 the same user sending their push token again keeps it', async () => {
      const { app } = buildUsersTestApp();
      await registerProfile(app);

      await registerProfile(app);

      expect(await storedTokens()).toEqual({ [TEST_USER.userId]: VALID_PROFILE.fcmToken });
    });

    it('SI-2 API-03 a phone without a push token takes no token from anyone', async () => {
      const { app } = buildUsersTestApp();
      const earlier = await insertUser(database, { fcm_token: VALID_PROFILE.fcmToken });

      await request(app)
        .put(ME)
        .set('Authorization', AUTHORIZATION)
        .send({ ...VALID_PROFILE, fcmToken: null });

      expect(await storedTokens()).toEqual({
        [earlier.id]: VALID_PROFILE.fcmToken,
        [TEST_USER.userId]: null,
      });
    });

    it('SED-1 API-29 a deleted account takes no token from anyone (401)', async () => {
      const { app } = buildUsersTestApp();
      const earlier = await insertUser(database, { fcm_token: VALID_PROFILE.fcmToken });
      await signInAccounts.delete(TEST_USER.userId);

      const response = await request(app)
        .put(ME)
        .set('Authorization', AUTHORIZATION)
        .send(VALID_PROFILE);

      expect(response.status).toBe(401);
      expect(await storedTokens()).toEqual({ [earlier.id]: VALID_PROFILE.fcmToken });
    });
  });

  it('API-03 accepts a phone that has no push token yet', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send({ ...VALID_PROFILE, fcmToken: null });

    expect(response.status).toBe(200);
  });

  it('API-03 stores the name without surrounding spaces', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send({ ...VALID_PROFILE, name: '  Ayesha Khan  ' });

    expect((response.body as { name: string }).name).toBe('Ayesha Khan');
  });

  it.each([
    ['phoneNumber', '03001234567'],
    ['phoneNumber', '+0300123456'],
    ['phoneNumber', '+92 300 1234567'],
    ['language', 'fr'],
    ['platform', 'windows'],
    ['name', '   '],
    ['name', 'x'.repeat(101)],
    ['appVersion', ''],
    ['fcmToken', ''],
    ['name', undefined],
    ['fcmToken', undefined],
  ])('API-03 rejects %s = %j with 400 and stores nothing', async (field, value) => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(ME)
      .set('Authorization', AUTHORIZATION)
      .send(withField(VALID_PROFILE, field, value));

    expect(response.status).toBe(400);
    const body = response.body as ErrorBody;
    expect(body.error.code).toBe('VALIDATION_FAILED');
    expect(body.error.message).toContain(`body.${field}`);
    expect((await getMe(app)).body).toMatchObject({ profile: null });
  });

  it('SEC-1 API-03 rejects a request without a token (401)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app).put(ME).send(VALID_PROFILE);

    expect(response.status).toBe(401);
  });
});

describe('API-04 PUT /me/preferences', () => {
  it('API-04 saves the four values as the user’s own (200), and GET /me returns them (FR-51)', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);

    const response = await request(app)
      .put(PREFERENCES)
      .set('Authorization', AUTHORIZATION)
      .send(VALID_PREFERENCES);

    expect(response.status).toBe(200);
    expect(response.body).toEqual(VALID_PREFERENCES);
    expect((await getMe(app)).body).toMatchObject({ preferences: VALID_PREFERENCES });
  });

  it.each([
    [
      'lowest',
      {
        safetyCheckTimeoutSeconds: 15,
        routeDeviationMeters: 50,
        delayThresholdMinutes: 5,
        lowBatteryPercent: 5,
      },
    ],
    [
      'highest',
      {
        safetyCheckTimeoutSeconds: 300,
        routeDeviationMeters: 1000,
        delayThresholdMinutes: 120,
        lowBatteryPercent: 50,
      },
    ],
  ])('FR-51 accepts the %s value of every DECISIONS A5 range', async (_case, preferences) => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);

    const response = await request(app)
      .put(PREFERENCES)
      .set('Authorization', AUTHORIZATION)
      .send(preferences);

    expect(response.status).toBe(200);
    expect(response.body).toEqual(preferences);
  });

  it.each([
    ['safetyCheckTimeoutSeconds', 14],
    ['safetyCheckTimeoutSeconds', 301],
    ['routeDeviationMeters', 49],
    ['routeDeviationMeters', 1001],
    ['delayThresholdMinutes', 4],
    ['delayThresholdMinutes', 121],
    ['lowBatteryPercent', 4],
    ['lowBatteryPercent', 51],
    ['safetyCheckTimeoutSeconds', 60.5],
    ['routeDeviationMeters', '100'],
    ['delayThresholdMinutes', null],
    ['lowBatteryPercent', undefined],
  ])('FR-51 rejects %s = %j with 400 and keeps the earlier values', async (field, value) => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);

    const response = await request(app)
      .put(PREFERENCES)
      .set('Authorization', AUTHORIZATION)
      .send(withField(VALID_PREFERENCES, field, value));

    expect(response.status).toBe(400);
    expect((response.body as ErrorBody).error.message).toContain(`body.${field}`);
    expect((await getMe(app)).body).toMatchObject({ preferences: SEEDED_DEFAULTS });
  });

  it('API-04 rejects preferences before the profile exists (400)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(PREFERENCES)
      .set('Authorization', AUTHORIZATION)
      .send(VALID_PREFERENCES);

    expect(response.status).toBe(400);
    expect(response.body).toEqual({
      error: { code: 'VALIDATION_FAILED', message: 'Create the profile first (PUT /me).' },
    });
  });

  it('SEC-2 API-04 rejects a request without a token (401)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app).put(PREFERENCES).send(VALID_PREFERENCES);

    expect(response.status).toBe(401);
  });
});

describe('API-05 PUT /me/consent', () => {
  it('API-05 records the onboarding confirmation and backup choice (200), and GET /me returns them', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);

    const response = await request(app)
      .put(CONSENT)
      .set('Authorization', AUTHORIZATION)
      .send(VALID_CONSENT);

    expect(response.status).toBe(200);
    expect(response.body).toEqual(VALID_CONSENT);
    expect((await getMe(app)).body).toMatchObject({ consent: VALID_CONSENT });
  });

  it('FR-57 replaces the earlier choice when the user changes it', async () => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);
    await request(app).put(CONSENT).set('Authorization', AUTHORIZATION).send(VALID_CONSENT);
    const changed = {
      onboardingConfirmedAt: '2026-12-04T08:15:30.000Z',
      profileBackupEnabled: false,
    };

    const response = await request(app)
      .put(CONSENT)
      .set('Authorization', AUTHORIZATION)
      .send(changed);

    expect(response.status).toBe(200);
    expect((await getMe(app)).body).toMatchObject({ consent: changed });
  });

  it.each([
    ['onboardingConfirmedAt', '2026-12-03 10:00'],
    ['onboardingConfirmedAt', '2026-12-03T15:00:00+05:00'],
    ['onboardingConfirmedAt', 'yesterday'],
    ['onboardingConfirmedAt', undefined],
    ['profileBackupEnabled', 'yes'],
    ['profileBackupEnabled', undefined],
  ])('API-05 rejects %s = %j with 400', async (field, value) => {
    const { app } = buildUsersTestApp();
    await registerProfile(app);

    const response = await request(app)
      .put(CONSENT)
      .set('Authorization', AUTHORIZATION)
      .send(withField(VALID_CONSENT, field, value));

    expect(response.status).toBe(400);
    expect((response.body as ErrorBody).error.message).toContain(`body.${field}`);
    expect((await getMe(app)).body).toMatchObject({ consent: null });
  });

  it('API-05 rejects consent before the profile exists (400)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app)
      .put(CONSENT)
      .set('Authorization', AUTHORIZATION)
      .send(VALID_CONSENT);

    expect(response.status).toBe(400);
    expect((response.body as ErrorBody).error.message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-2 API-05 rejects a request without a token (401)', async () => {
    const { app } = buildUsersTestApp();

    const response = await request(app).put(CONSENT).send(VALID_CONSENT);

    expect(response.status).toBe(401);
  });
});
