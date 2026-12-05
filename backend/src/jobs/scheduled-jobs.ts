import type { Logger } from '../core/logging/logger.ts';
import type { JobScheduler } from '../integrations/scheduler/job-scheduler.ts';
import type { Job } from './job.ts';

export interface ScheduledJobsDependencies {
  readonly scheduler: JobScheduler;
  readonly jobs: readonly Job[];
  readonly logger: Logger;
}

/**
 * Starts and stops the backend's jobs. A run that fails is logged at ERROR, and the job
 * runs again at its next time: a failed job never stops the server.
 */
export class ScheduledJobs {
  private readonly scheduler: JobScheduler;
  private readonly jobs: readonly Job[];
  private readonly logger: Logger;

  constructor({ scheduler, jobs, logger }: ScheduledJobsDependencies) {
    this.scheduler = scheduler;
    this.jobs = jobs;
    this.logger = logger;
  }

  start(): void {
    for (const job of this.jobs) {
      this.scheduler.schedule(job.name, job.schedule, () => this.run(job));
    }
  }

  stop(): Promise<void> {
    return this.scheduler.stopAll();
  }

  private async run(job: Job): Promise<void> {
    try {
      await job.run();
    } catch (error) {
      this.logger.error('A scheduled job failed', { job: job.name, err: error });
    }
  }
}
