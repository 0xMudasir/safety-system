import { createServer } from 'node:http';
import type { AddressInfo } from 'node:net';
import { io, type Socket } from 'socket.io-client';
import { SIGNALING_PATH } from '../../src/config/constants.ts';
import { createSignalingServer } from '../../src/container.ts';
import type { AccountStanding } from '../../src/core/auth/authentication.ts';
import type { SocketAck } from '../../src/core/realtime/socket-events.ts';
import type { VoiceService } from '../../src/modules/voice/voice.service.ts';
import { FakeTokenVerifier } from './auth/fake-token-verifier.ts';
import { RecordingSecurityEventRecorder } from './auth/recording-security-event-recorder.ts';
import { RecordingLogger } from './recording-logger.ts';

/** Long enough for a local round trip; a test fails instead of hanging. */
const EVENT_TIMEOUT_MILLISECONDS = 2000;

export type TestClient = Socket;

export interface TestSignaling {
  readonly tokenVerifier: FakeTokenVerifier;
  readonly securityEvents: RecordingSecurityEventRecorder;
  readonly logger: RecordingLogger;
  /** Connects a client as a phone does; rejects with the connect_error when refused. */
  connect(token?: string): Promise<TestClient>;
  /** Disconnects every client and stops the server. */
  close(): Promise<void>;
}

/**
 * Starts the real signaling server on a free local port, with a fake token verifier and
 * a recording security log, and the given services.
 */
export async function startTestSignaling(services: {
  readonly voiceService: VoiceService;
  readonly accountStanding: AccountStanding;
}): Promise<TestSignaling> {
  const tokenVerifier = new FakeTokenVerifier();
  const securityEvents = new RecordingSecurityEventRecorder();
  const logger = new RecordingLogger();
  const signaling = createSignalingServer({
    voiceService: services.voiceService,
    accountStanding: services.accountStanding,
    tokenVerifier,
    securityEventRecorder: securityEvents,
    logger,
  });
  const httpServer = createServer();
  signaling.attach(httpServer);
  await new Promise<void>((resolve) => httpServer.listen(0, '127.0.0.1', resolve));
  const { port } = httpServer.address() as AddressInfo;
  const clients: TestClient[] = [];

  const connect = (token?: string): Promise<TestClient> => {
    const client = io(`http://127.0.0.1:${String(port)}`, {
      path: SIGNALING_PATH,
      auth: token === undefined ? {} : { token },
      transports: ['websocket'],
      reconnection: false,
      forceNew: true,
    });
    clients.push(client);
    return new Promise((resolve, reject) => {
      client.once('connect', () => {
        resolve(client);
      });
      client.once('connect_error', reject);
    });
  };

  const close = async (): Promise<void> => {
    for (const client of clients) {
      client.close();
    }
    await signaling.close();
  };

  return { tokenVerifier, securityEvents, logger, connect, close };
}

/** Sends an event and waits for the server's acknowledgement. */
export function send(client: TestClient, event: string, payload: unknown): Promise<SocketAck> {
  return client
    .timeout(EVENT_TIMEOUT_MILLISECONDS)
    .emitWithAck(event, payload) as Promise<SocketAck>;
}

/** The next time the server sends this event to the client. */
export function nextEvent(client: TestClient, event: string): Promise<unknown> {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      reject(new Error(`No "${event}" event arrived`));
    }, EVENT_TIMEOUT_MILLISECONDS);
    client.once(event, (payload: unknown) => {
      clearTimeout(timer);
      resolve(payload);
    });
  });
}

/** Every payload of this event the client receives from now on. */
export function collectEvents(client: TestClient, event: string): unknown[] {
  const received: unknown[] = [];
  client.on(event, (payload: unknown) => {
    received.push(payload);
  });
  return received;
}
