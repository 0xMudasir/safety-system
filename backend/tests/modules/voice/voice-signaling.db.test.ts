import { randomUUID } from 'node:crypto';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken, UNVERIFIED_USER } from '../../support/auth/fake-token-verifier.ts';
import { buildTestServices } from '../../support/build-test-services.ts';
import {
  insertActiveTrustedContact,
  insertIncident,
  insertUser,
  LATER,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import {
  collectEvents,
  nextEvent,
  send,
  startTestSignaling,
  type TestClient,
  type TestSignaling,
} from '../../support/test-signaling.ts';

const database = useTestDatabase();

const OFFER_SDP =
  'v=0\r\no=- 4611731400430051336 2 IN IP4 127.0.0.1\r\ns=-\r\nm=audio 9 RTP/AVP 111';
const ANSWER_SDP =
  'v=0\r\no=- 1820347152398341561 2 IN IP4 127.0.0.1\r\ns=-\r\nm=audio 9 RTP/AVP 111';
const CANDIDATE = {
  candidate: 'candidate:842163049 1 udp 1677729535 198.51.100.7 49160 typ relay',
  sdpMid: '0',
  sdpMLineIndex: 0,
};

let signaling: TestSignaling;
let incidentId: string;
/** The signed-in clients' tokens: the user, a contact authorized for SOS voice, and not. */
let saraToken: string;
let saraUserId: string;
let bilalToken: string;
let bilalUserId: string;
let strangerToken: string;

beforeEach(async () => {
  const services = buildTestServices(database);
  signaling = await startTestSignaling({
    voiceService: services.voiceService,
    accountStanding: services.usersService,
  });

  const owner = await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email });
  incidentId = (await insertIncident(database, owner.id)).id;
  saraUserId = (await insertActiveTrustedContact(database, owner.id)).contact_user_id ?? '';
  bilalUserId =
    (await insertActiveTrustedContact(database, owner.id, { link: { voice_authorized: false } }))
      .contact_user_id ?? '';
  saraToken = tokenFor(saraUserId);
  bilalToken = tokenFor(bilalUserId);
  strangerToken = tokenFor((await insertUser(database)).id);
});

afterEach(async () => {
  await signaling.close();
});

function tokenFor(userId: string): string {
  const token = `test-token-${userId}`;
  signaling.tokenVerifier.accept(token, { ...TEST_USER, userId, email: `${userId}@example.com` });
  return token;
}

/** Connects and joins; returns the client and the peers it found in the session. */
async function joined(token: string): Promise<{ client: TestClient; peers: unknown }> {
  const client = await signaling.connect(token);
  const ack = await send(client, 'join', { incidentId });
  if (!ack.ok) {
    throw new Error(`join was refused: ${ack.error.code}`);
  }
  return { client, peers: ack.peers };
}

/**
 * A round trip on the client's own connection. The server sends events to one client in
 * order, so anything sent to it before this point has arrived by the time this returns.
 */
async function settle(client: TestClient): Promise<void> {
  await send(client, 'leave', { incidentId: randomUUID() });
}

describe('Voice signaling: connecting (SEC-1, SRS 5.3 Voice Signaling)', () => {
  it.each([
    ['without a token', undefined],
    ['with a forged token', TestToken.FORGED],
    ['with an expired token', TestToken.EXPIRED],
    ['with an unverified email', TestToken.UNVERIFIED_USER],
  ])('SEC-1 refuses a connection %s (401) and logs it once', async (_case, token) => {
    const refused = signaling.connect(token);

    await expect(refused).rejects.toMatchObject({
      data: { code: 'UNAUTHENTICATED' },
    });
    expect(signaling.securityEvents.events).toEqual([
      {
        type: 'invalid_token',
        userId: token === TestToken.UNVERIFIED_USER ? UNVERIFIED_USER.userId : undefined,
        endpoint: 'SOCKET connect',
      },
    ]);
  });

  it('API-28 refuses a suspended account (403) and logs it once', async () => {
    const suspended = await insertUser(database, { account_status: 'suspended' });

    await expect(signaling.connect(tokenFor(suspended.id))).rejects.toMatchObject({
      data: { code: 'FORBIDDEN', message: 'This account is suspended.' },
    });
    expect(signaling.securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: suspended.id, endpoint: 'SOCKET connect' },
    ]);
  });

  it('SEC-1 accepts a signed-in user with a verified email', async () => {
    const client = await signaling.connect(TestToken.USER);

    expect(client.connected).toBe(true);
  });
});

describe('Voice signaling: join (FR-29, FR-30, FR-31)', () => {
  it('FR-29 FR-31 lets the user and an authorized contact join, and tells the user who joined', async () => {
    const owner = await joined(TestToken.USER);
    const peerJoined = nextEvent(owner.client, 'join');

    const sara = await joined(saraToken);

    expect(owner.peers).toEqual([]);
    expect(sara.peers).toEqual([{ peerId: owner.client.id, userId: TEST_USER.userId }]);
    expect(await peerJoined).toEqual({ incidentId, peerId: sara.client.id, userId: saraUserId });
  });

  it('FR-29 a participant who joins again sees only the others, and no one is told twice', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const joins = collectEvents(owner.client, 'join');

    const ack = await send(sara.client, 'join', { incidentId });

    expect(ack).toEqual({
      ok: true,
      peers: [{ peerId: owner.client.id, userId: TEST_USER.userId }],
    });
    await settle(owner.client);
    expect(joins).toEqual([]);
  });

  it("FR-29 FR-30 refuses a contact who isn't authorized for SOS voice (403), logs it, and tells no one", async () => {
    const owner = await joined(TestToken.USER);
    const joins = collectEvents(owner.client, 'join');
    const bilal = await signaling.connect(bilalToken);

    const ack = await send(bilal, 'join', { incidentId });

    expect(ack).toEqual({
      ok: false,
      error: {
        code: 'FORBIDDEN',
        message: 'Only the user and their contacts authorized for SOS voice can use this session.',
      },
    });
    expect(signaling.securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: bilalUserId, endpoint: 'SOCKET join' },
    ]);
    await settle(owner.client);
    expect(joins).toEqual([]);
  });

  it("SED-2 refuses someone who isn't the user's contact (403)", async () => {
    const stranger = await signaling.connect(strangerToken);

    const ack = await send(stranger, 'join', { incidentId });

    expect(ack).toMatchObject({ ok: false, error: { code: 'FORBIDDEN' } });
  });

  it('FR-28 refuses to join once the emergency has ended (400)', async () => {
    const ended = await insertIncident(database, TEST_USER.userId, { ended_at: LATER });
    const owner = await signaling.connect(TestToken.USER);

    const ack = await send(owner, 'join', { incidentId: ended.id });

    expect(ack).toEqual({
      ok: false,
      error: { code: 'VALIDATION_FAILED', message: 'This emergency has already ended.' },
    });
  });

  it('FR-29 refuses an unknown incident (404)', async () => {
    const owner = await signaling.connect(TestToken.USER);

    const ack = await send(owner, 'join', { incidentId: randomUUID() });

    expect(ack).toMatchObject({ ok: false, error: { code: 'NOT_FOUND' } });
  });

  it.each([[{ incidentId: 'incident-1' }], [{}], ['not an object']])(
    'SED-8 refuses a join payload of %j (400)',
    async (payload) => {
      const owner = await signaling.connect(TestToken.USER);

      const ack = await send(owner, 'join', payload);

      expect(ack).toMatchObject({ ok: false, error: { code: 'VALIDATION_FAILED' } });
    },
  );
});

describe('Voice signaling: offer, answer and ICE candidates (FR-29)', () => {
  it('FR-29 two participants exchange an offer, an answer and ICE candidates', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const ownerId = owner.client.id ?? '';
    const saraId = sara.client.id ?? '';

    const offer = nextEvent(owner.client, 'offer');
    expect(await send(sara.client, 'offer', { incidentId, to: ownerId, sdp: OFFER_SDP })).toEqual({
      ok: true,
    });
    expect(await offer).toEqual({ incidentId, from: saraId, userId: saraUserId, sdp: OFFER_SDP });

    const answer = nextEvent(sara.client, 'answer');
    await send(owner.client, 'answer', { incidentId, to: saraId, sdp: ANSWER_SDP });
    expect(await answer).toEqual({
      incidentId,
      from: ownerId,
      userId: TEST_USER.userId,
      sdp: ANSWER_SDP,
    });

    const ownersCandidate = nextEvent(sara.client, 'ice-candidate');
    const sarasCandidate = nextEvent(owner.client, 'ice-candidate');
    await send(owner.client, 'ice-candidate', { incidentId, to: saraId, candidate: CANDIDATE });
    await send(sara.client, 'ice-candidate', { incidentId, to: ownerId, candidate: CANDIDATE });
    expect(await ownersCandidate).toEqual({
      incidentId,
      from: ownerId,
      userId: TEST_USER.userId,
      candidate: CANDIDATE,
    });
    expect(await sarasCandidate).toMatchObject({ from: saraId, candidate: CANDIDATE });
  });

  it("FR-29 refuses a signal from a client that hasn't joined (403) and passes nothing on", async () => {
    const owner = await joined(TestToken.USER);
    const offers = collectEvents(owner.client, 'offer');
    const bilal = await signaling.connect(bilalToken);

    const ack = await send(bilal, 'offer', { incidentId, to: owner.client.id, sdp: OFFER_SDP });

    expect(ack).toEqual({
      ok: false,
      error: { code: 'FORBIDDEN', message: 'Join the voice session of this incident first.' },
    });
    expect(signaling.securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: bilalUserId, endpoint: 'SOCKET offer' },
    ]);
    await settle(owner.client);
    expect(offers).toEqual([]);
  });

  it("FR-29 refuses a signal to a connection that isn't in the session (404)", async () => {
    const owner = await joined(TestToken.USER);
    const outsider = await signaling.connect(strangerToken);

    const ack = await send(owner.client, 'offer', {
      incidentId,
      to: outsider.id,
      sdp: OFFER_SDP,
    });

    expect(ack).toEqual({
      ok: false,
      error: { code: 'NOT_FOUND', message: 'That participant is not in the voice session.' },
    });
  });

  it('FR-30 a contact whose SOS voice is turned off after joining is taken out of the session (403)', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const offers = collectEvents(owner.client, 'offer');
    const left = nextEvent(owner.client, 'leave');
    await database.execute(
      sql`UPDATE trusted_contacts SET voice_authorized = false WHERE contact_user_id = ${saraUserId}`,
    );

    const ack = await send(sara.client, 'offer', {
      incidentId,
      to: owner.client.id,
      sdp: OFFER_SDP,
    });

    expect(ack).toMatchObject({ ok: false, error: { code: 'FORBIDDEN' } });
    expect(await left).toEqual({ incidentId, peerId: sara.client.id, userId: saraUserId });
    await settle(owner.client);
    expect(offers).toEqual([]);
  });

  it('FR-28 passes no more signals once the emergency has ended (400)', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const candidates = collectEvents(sara.client, 'ice-candidate');
    await database.execute(sql`UPDATE incidents SET ended_at = now() WHERE id = ${incidentId}`);

    const ack = await send(owner.client, 'ice-candidate', {
      incidentId,
      to: sara.client.id,
      candidate: CANDIDATE,
    });

    expect(ack).toMatchObject({ ok: false, error: { code: 'VALIDATION_FAILED' } });
    await settle(sara.client);
    expect(candidates).toEqual([]);
  });

  it.each([
    ['offer', { to: 'peer', sdp: '' }],
    ['answer', { to: '', sdp: ANSWER_SDP }],
    ['ice-candidate', { to: 'peer', candidate: { ...CANDIDATE, sdpMLineIndex: -1 } }],
  ])('SED-8 refuses an invalid %s (400)', async (event, payload) => {
    const owner = await joined(TestToken.USER);

    const ack = await send(owner.client, event, { incidentId, ...payload });

    expect(ack).toMatchObject({ ok: false, error: { code: 'VALIDATION_FAILED' } });
  });
});

describe('Voice signaling: leave (FR-33)', () => {
  it('FR-33 tells the others when a participant leaves', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const left = nextEvent(owner.client, 'leave');

    expect(await send(sara.client, 'leave', { incidentId })).toEqual({ ok: true });

    expect(await left).toEqual({ incidentId, peerId: sara.client.id, userId: saraUserId });
  });

  it('FR-33 tells the others when a participant loses the connection', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    const saraId = sara.client.id;
    const left = nextEvent(owner.client, 'leave');

    sara.client.disconnect();

    expect(await left).toEqual({ incidentId, peerId: saraId, userId: saraUserId });
  });

  it('FR-33 a participant who left gets no more signals from the session', async () => {
    const owner = await joined(TestToken.USER);
    const sara = await joined(saraToken);
    await send(sara.client, 'leave', { incidentId });

    const ack = await send(owner.client, 'offer', {
      incidentId,
      to: sara.client.id,
      sdp: OFFER_SDP,
    });

    expect(ack).toMatchObject({ ok: false, error: { code: 'NOT_FOUND' } });
  });
});
