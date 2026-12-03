import { createServices, type Services } from '../../src/container.ts';
import type { QueryRunner } from '../../src/db/query-runner.ts';
import { RandomInviteCodeGenerator } from '../../src/integrations/invite-codes/invite-code-generator.ts';
import { RecordingLogger } from './recording-logger.ts';
import { RecordingPushSender } from './recording-push-sender.ts';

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
    logger,
  });
  return { ...services, pushSender, logger };
}
