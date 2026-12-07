import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { INVITE_CODE_PATTERN } from '../../../src/config/constants.ts';
import { createUserRouters } from '../../../src/container.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { buildTestServices } from '../../support/build-test-services.ts';
import { insertUser, type UserRow } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const OWNER_PHONE = '+923001111111';
const CONTACT_PHONE = '+923002222222';
const CONTACT_TOKEN = 'test-token-contact-person';
const STRANGER_TOKEN = 'test-token-stranger';

const VALID_CONTACT = {
  contactName: 'Sara Ahmed',
  phoneNumber: CONTACT_PHONE,
  sosSharing: true,
  voiceAuthorized: false,
};

interface SavedContactBody {
  id: string;
  status: string;
  inviteCode?: string;
}

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let securityEvents: TestApp['securityEvents'];
let owner: UserRow;
let contactPerson: UserRow;
let stranger: UserRow;

/**
 * The real services, wired as in production, on the test database; Firebase is faked.
 * Three registered people: the owner (TEST_USER), the person they invite, and a stranger.
 */
beforeEach(async () => {
  const services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  });
  app = testApp.app;
  securityEvents = testApp.securityEvents;

  owner = await insertUser(database, {
    id: TEST_USER.userId,
    email: TEST_USER.email,
    name: 'Ayesha Khan',
    phone_number: OWNER_PHONE,
  });
  contactPerson = await insertUser(database, { phone_number: CONTACT_PHONE });
  stranger = await insertUser(database);
  testApp.tokenVerifier.accept(CONTACT_TOKEN, {
    ...TEST_USER,
    userId: contactPerson.id,
    email: contactPerson.email,
  });
  testApp.tokenVerifier.accept(STRANGER_TOKEN, {
    ...TEST_USER,
    userId: stranger.id,
    email: stranger.email,
  });
});

function putContact(id: string, body: object = VALID_CONTACT, authorization = OWNER): request.Test {
  return request(app).put(`/api/v1/contacts/${id}`).set('Authorization', authorization).send(body);
}

function acceptInvite(inviteCode: string, authorization = `Bearer ${CONTACT_TOKEN}`): request.Test {
  return request(app)
    .post('/api/v1/invites/accept')
    .set('Authorization', authorization)
    .send({ inviteCode });
}

function previewInvite(
  inviteCode: string,
  authorization = `Bearer ${CONTACT_TOKEN}`,
): request.Test {
  return request(app)
    .post('/api/v1/invites/preview')
    .set('Authorization', authorization)
    .send({ inviteCode });
}

function listContacts(authorization = OWNER): request.Test {
  return request(app).get('/api/v1/contacts').set('Authorization', authorization);
}

/** Adds the contact and returns its invite code. */
async function addContact(id: string, body: object = VALID_CONTACT): Promise<string> {
  const response = await putContact(id, body);
  expect(response.status).toBe(200);
  const inviteCode = (response.body as SavedContactBody).inviteCode;
  if (inviteCode === undefined) {
    throw new Error('A new contact came back without an invite code');
  }
  return inviteCode;
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

async function countContacts(): Promise<number> {
  const row = await database.one(
    sql`SELECT count(*)::integer AS count FROM trusted_contacts`,
    z.object({ count: z.number() }),
  );
  return row?.count ?? 0;
}

describe('API-07 PUT /contacts/{id}', () => {
  it('API-07 adds a pending contact and returns a single-use invite code (FR-52)', async () => {
    const id = randomUUID();

    const response = await putContact(id);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      id,
      ...VALID_CONTACT,
      status: 'invite_pending',
      inviteCode: expect.stringMatching(INVITE_CODE_PATTERN) as string,
    });
  });

  it('BR-13 answers a repeated PUT with the same contact and invite code, storing one row', async () => {
    const id = randomUUID();
    const first = await putContact(id);

    const repeated = await putContact(id);

    expect(repeated.status).toBe(200);
    expect(repeated.body).toEqual(first.body);
    expect(await countContacts()).toBe(1);
  });

  it('API-07 edits the name, SOS sharing and voice authorization of a contact (FR-30, BR-7)', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);
    const edited = {
      ...VALID_CONTACT,
      contactName: 'Sara A.',
      sosSharing: false,
      voiceAuthorized: true,
    };

    const response = await putContact(id, edited);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...edited, status: 'invite_pending', inviteCode });
  });

  it('BR-18 keeps an accepted contact active after an edit, and no longer shows the used code', async () => {
    const id = randomUUID();
    await acceptInvite(await addContact(id));

    const response = await putContact(id, { ...VALID_CONTACT, voiceAuthorized: true });

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      id,
      ...VALID_CONTACT,
      voiceAuthorized: true,
      status: 'active',
    });
  });

  it("FR-52 refuses the owner's own phone number (400)", async () => {
    const response = await putContact(randomUUID(), { ...VALID_CONTACT, phoneNumber: OWNER_PHONE });

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: 'A trusted contact cannot have your own phone number.',
    });
  });

  it('FR-52 refuses a phone number that is already one of the contacts (409) and changes nothing', async () => {
    await addContact(randomUUID());

    const response = await putContact(randomUUID(), {
      ...VALID_CONTACT,
      contactName: 'Sara again',
    });

    expect(response.status).toBe(409);
    expect(errorOf(response).code).toBe('CONFLICT');
    expect(await countContacts()).toBe(1);
  });

  it('FR-52 lets two different owners add the same person', async () => {
    await addContact(randomUUID());

    const response = await putContact(randomUUID(), VALID_CONTACT, `Bearer ${STRANGER_TOKEN}`);

    expect(response.status).toBe(200);
  });

  it.each([
    ['phoneNumber', '03002222222'],
    ['phoneNumber', ''],
    ['phoneNumber', undefined],
    ['contactName', '  '],
    ['sosSharing', 'yes'],
    ['voiceAuthorized', undefined],
  ])('FR-52 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putContact(randomUUID(), withField(VALID_CONTACT, field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain(`body.${field}`);
    expect(await countContacts()).toBe(0);
  });

  it('API-07 refuses an ID that is not a UUID (400)', async () => {
    const response = await putContact('contact-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.id');
  });

  it("SED-2 refuses to change another user's contact (403), logs it once and changes nothing", async () => {
    const id = randomUUID();
    await addContact(id);

    const response = await putContact(
      id,
      { ...VALID_CONTACT, contactName: 'Hijacked' },
      `Bearer ${STRANGER_TOKEN}`,
    );

    expect(response.status).toBe(403);
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: stranger.id,
        endpoint: `PUT /api/v1/contacts/${id}`,
      },
    ]);
    const list = await listContacts();
    expect((list.body as { contactName: string }[])[0]?.contactName).toBe('Sara Ahmed');
  });

  it('API-07 needs the owner’s profile first (400)', async () => {
    await database.execute(sql`DELETE FROM users WHERE id = ${owner.id}`);

    const response = await putContact(randomUUID());

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-2 API-07 refuses a request without a token (401)', async () => {
    const response = await request(app).put(`/api/v1/contacts/${randomUUID()}`).send(VALID_CONTACT);

    expect(response.status).toBe(401);
  });
});

describe('API-06 GET /contacts', () => {
  it('API-06 lists only the signed-in user’s contacts, with the six listed fields (BR-11)', async () => {
    const first = randomUUID();
    const second = randomUUID();
    await addContact(first);
    await addContact(second, {
      ...VALID_CONTACT,
      contactName: 'Bilal',
      phoneNumber: '+923003333333',
    });
    await putContact(randomUUID(), VALID_CONTACT, `Bearer ${STRANGER_TOKEN}`);

    const response = await listContacts();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      { id: first, ...VALID_CONTACT, status: 'invite_pending' },
      {
        id: second,
        ...VALID_CONTACT,
        contactName: 'Bilal',
        phoneNumber: '+923003333333',
        status: 'invite_pending',
      },
    ]);
  });

  it('API-06 answers an empty list when there are no contacts', async () => {
    const response = await listContacts();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([]);
  });

  it('SEC-1 API-06 refuses a request without a token (401)', async () => {
    const response = await request(app).get('/api/v1/contacts');

    expect(response.status).toBe(401);
  });
});

describe('API-08 DELETE /contacts/{id}', () => {
  it('API-08 removes the contact (204), so it is no longer listed (FR-52)', async () => {
    const id = randomUUID();
    await addContact(id);

    const response = await request(app)
      .delete(`/api/v1/contacts/${id}`)
      .set('Authorization', OWNER);

    expect(response.status).toBe(204);
    expect((await listContacts()).body).toEqual([]);
  });

  it('API-08 answers 404 for an unknown contact', async () => {
    const response = await request(app)
      .delete(`/api/v1/contacts/${randomUUID()}`)
      .set('Authorization', OWNER);

    expect(response.status).toBe(404);
    expect(errorOf(response).code).toBe('NOT_FOUND');
  });

  it("SED-2 refuses to remove another user's contact (403) and keeps it", async () => {
    const id = randomUUID();
    await addContact(id);

    const response = await request(app)
      .delete(`/api/v1/contacts/${id}`)
      .set('Authorization', `Bearer ${STRANGER_TOKEN}`);

    expect(response.status).toBe(403);
    expect(await countContacts()).toBe(1);
    expect(securityEvents.events).toHaveLength(1);
  });

  it('API-08 refuses an ID that is not a UUID (400)', async () => {
    const response = await request(app)
      .delete('/api/v1/contacts/contact-1')
      .set('Authorization', OWNER);

    expect(response.status).toBe(400);
  });

  it('SEC-2 API-08 refuses a request without a token (401)', async () => {
    const response = await request(app).delete(`/api/v1/contacts/${randomUUID()}`);

    expect(response.status).toBe(401);
  });
});

describe('API-09 POST /invites/accept', () => {
  it('API-09 makes the invited person an active contact, linked to their account (BR-18, UC-13)', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);

    const response = await acceptInvite(inviteCode);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      id,
      ownerName: 'Ayesha Khan',
      status: 'active',
      acceptedAt: expect.stringMatching(/Z$/) as string,
    });
    expect((await listContacts()).body).toEqual([{ id, ...VALID_CONTACT, status: 'active' }]);
    const link = await database.one(
      sql`SELECT contact_user_id FROM trusted_contacts WHERE id = ${id}`,
      z.object({ contact_user_id: z.string().nullable() }),
    );
    expect(link?.contact_user_id).toBe(contactPerson.id);
  });

  it('BR-18 keeps an invited person pending, with no account linked, until they accept', async () => {
    const id = randomUUID();
    await addContact(id);

    const link = await database.one(
      sql`SELECT status, contact_user_id FROM trusted_contacts WHERE id = ${id}`,
      z.object({ status: z.string(), contact_user_id: z.string().nullable() }),
    );

    expect(link).toEqual({ status: 'invite_pending', contact_user_id: null });
  });

  it('A5.10 accepts a code typed in small letters with spaces around it', async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await acceptInvite(`  ${inviteCode.toLowerCase()} `);

    expect(response.status).toBe(200);
  });

  it('API-09 refuses the owner accepting their own invite (400)', async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await acceptInvite(inviteCode, OWNER);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('You cannot accept your own invite.');
  });

  it('API-09 answers 404 for a code nobody was given', async () => {
    await addContact(randomUUID());

    const response = await acceptInvite('ABCDEFGH');

    expect(response.status).toBe(404);
    expect(errorOf(response).code).toBe('NOT_FOUND');
  });

  it.each(['ABC', 'ABCDEFG0', 'ABCDEFGHJ', ''])(
    'A5.10 refuses %j, which is not an invite code (400)',
    async (inviteCode) => {
      const response = await acceptInvite(inviteCode);

      expect(response.status).toBe(400);
      expect(errorOf(response).message).toContain('body.inviteCode');
    },
  );

  it('A5.10 refuses a code someone else has already used (409); the first link stays', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);
    await acceptInvite(inviteCode);

    const response = await acceptInvite(inviteCode, `Bearer ${STRANGER_TOKEN}`);

    expect(response.status).toBe(409);
    expect(errorOf(response)).toEqual({
      code: 'CONFLICT',
      message: 'This invite has already been used.',
    });
    const link = await database.one(
      sql`SELECT contact_user_id FROM trusted_contacts WHERE id = ${id}`,
      z.object({ contact_user_id: z.string().nullable() }),
    );
    expect(link?.contact_user_id).toBe(contactPerson.id);
  });

  it('A5.10 lets only one of two people accepting the same code at once succeed (409 for the other)', async () => {
    const inviteCode = await addContact(randomUUID());

    const responses = await Promise.all([
      acceptInvite(inviteCode),
      acceptInvite(inviteCode, `Bearer ${STRANGER_TOKEN}`),
    ]);

    expect(responses.map((response) => response.status).sort()).toEqual([200, 409]);
  });

  it('API-09 answers a repeated accept by the same person with the same link (200)', async () => {
    const inviteCode = await addContact(randomUUID());
    const first = await acceptInvite(inviteCode);

    const repeated = await acceptInvite(inviteCode);

    expect(repeated.status).toBe(200);
    expect(repeated.body).toEqual(first.body);
  });

  it('API-09 needs the accepting person’s profile first (400)', async () => {
    const inviteCode = await addContact(randomUUID());
    await database.execute(sql`DELETE FROM users WHERE id = ${contactPerson.id}`);

    const response = await acceptInvite(inviteCode);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-1 API-09 refuses a request without a token (401)', async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await request(app).post('/api/v1/invites/accept').send({ inviteCode });

    expect(response.status).toBe(401);
  });

  it('FR-52 a removed contact’s invite can no longer be accepted (404)', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);
    await request(app).delete(`/api/v1/contacts/${id}`).set('Authorization', OWNER);

    const response = await acceptInvite(inviteCode);

    expect(response.status).toBe(404);
  });
});

describe('API-36 POST /invites/preview', () => {
  it('API-36 names the person who sent the invite, and leaves it pending (BR-18, D-031)', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);

    const response = await previewInvite(inviteCode);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ ownerName: 'Ayesha Khan' });
    expect((await listContacts()).body).toEqual([
      { id, ...VALID_CONTACT, status: 'invite_pending' },
    ]);
  });

  it('A5.10 reads a code typed in small letters with spaces around it', async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await previewInvite(`  ${inviteCode.toLowerCase()} `);

    expect(response.status).toBe(200);
  });

  it('A5.10 refuses a value that is not an invite code (400)', async () => {
    const response = await previewInvite('ABCDEFG0');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('body.inviteCode');
  });

  it("API-36 refuses the owner's own invite (400)", async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await previewInvite(inviteCode, OWNER);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('You cannot accept your own invite.');
  });

  it('API-36 answers 404 for a code nobody was given', async () => {
    await addContact(randomUUID());

    const response = await previewInvite('ABCDEFGH');

    expect(response.status).toBe(404);
  });

  it('A5.10 refuses a code someone else has already used (409)', async () => {
    const inviteCode = await addContact(randomUUID());
    await acceptInvite(inviteCode);

    const response = await previewInvite(inviteCode, `Bearer ${STRANGER_TOKEN}`);

    expect(response.status).toBe(409);
    expect(errorOf(response).code).toBe('CONFLICT');
  });

  it('API-36 lets the person who accepted the invite look at it again (200)', async () => {
    const inviteCode = await addContact(randomUUID());
    await acceptInvite(inviteCode);

    const response = await previewInvite(inviteCode);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ ownerName: 'Ayesha Khan' });
  });

  it('API-36 needs the person’s profile first (400)', async () => {
    const inviteCode = await addContact(randomUUID());
    await database.execute(sql`DELETE FROM users WHERE id = ${contactPerson.id}`);

    const response = await previewInvite(inviteCode);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-1 API-36 refuses a request without a token (401), and the log has no code', async () => {
    const inviteCode = await addContact(randomUUID());

    const response = await request(app).post('/api/v1/invites/preview').send({ inviteCode });

    expect(response.status).toBe(401);
    expect(securityEvents.events).toHaveLength(1);
    expect(JSON.stringify(securityEvents.events)).not.toContain(inviteCode);
  });

  it('FR-52 a removed contact’s invite can no longer be looked at (404)', async () => {
    const id = randomUUID();
    const inviteCode = await addContact(id);
    await request(app).delete(`/api/v1/contacts/${id}`).set('Authorization', OWNER);

    const response = await previewInvite(inviteCode);

    expect(response.status).toBe(404);
  });
});
