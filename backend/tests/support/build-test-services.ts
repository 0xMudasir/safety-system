import { createServices, type Services } from '../../src/container.ts';
import type { QueryRunner } from '../../src/db/query-runner.ts';
import { RandomInviteCodeGenerator } from '../../src/integrations/invite-codes/invite-code-generator.ts';
import { CoturnCredentialIssuer } from '../../src/integrations/turn/coturn-credential-issuer.ts';
import { TURN_CREDENTIAL_LIFETIME_SECONDS } from '../../src/config/constants.ts';
import { FixedClock } from './fixed-clock.ts';
import { RecordingLogger } from './recording-logger.ts';
import { RecordingPushSender } from './recording-push-sender.ts';

/** The TURN settings of the test services: a test secret and a fixed time. */
export const TEST_TURN = {
  sharedSecret: 'test-turn-secret-0123456789abcdef',
  urls: ['turn:127.0.0.1:3478?transport=udp', 'turn:127.0.0.1:3478?transport=tcp'],
  now: new Date('2026-12-03T10:00:00.000Z'),
} as const;

export interface TestServices extends Services {
  readonly pushSender: RecordingPushSender;
  /** The logger the services write to (the app's own logger is separate). */
  readonly logger: RecordingLogger;
}

/** The real services, wired as in production, with fakes only for push and logging. */
export function buildTestServices(database: QueryRunner): TestServices {
  const pushSender = new RecordingPushSender();
  const logger = new RecordingLogger();
  const services = createServices(database, {
    inviteCodes: new RandomInviteCodeGenerator(),
    pushSender,
    turnCredentials: new CoturnCredentialIssuer({
      sharedSecret: TEST_TURN.sharedSecret,
      urls: TEST_TURN.urls,
      lifetimeSeconds: TURN_CREDENTIAL_LIFETIME_SECONDS,
      clock: new FixedClock(TEST_TURN.now),
    }),
    logger,
  });
  return { ...services, pushSender, logger };
}
