import { schedule, type ScheduledTask } from 'node-cron';
import { JOB_TIME_ZONE } from '../../config/constants.ts';
import type { Logger } from '../../core/logging/logger.ts';
import type { JobScheduler } from './job-scheduler.ts';

/** The schedules run with `node-cron` (DECISIONS A2.6), in UTC, never overlapping. */
export class NodeCronScheduler implements JobScheduler {
  private readonly logger: Logger;
  private readonly tasks: ScheduledTask[] = [];

  constructor(logger: Logger) {
    this.logger = logger;
  }

  schedule(name: string, cronExpression: string, task: () => Promise<void>): void {
    this.tasks.push(
      schedule(cronExpression, task, {
        name,
        timezone: JOB_TIME_ZONE,
        noOverlap: true,
        // node-cron's own messages go to the app log; only WARN and ERROR (CLAUDE.md §4).
        logger: {
          info: () => undefined,
          debug: () => undefined,
          warn: (message) => {
            this.logger.warn(message, { job: name });
          },
          error: (message, error) => {
            this.logger.error(String(message), { job: name, err: error });
          },
        },
      }),
    );
  }

  async stopAll(): Promise<void> {
    await Promise.all(
      this.tasks.splice(0).map(async (task) => {
        await task.destroy();
      }),
    );
  }
}
