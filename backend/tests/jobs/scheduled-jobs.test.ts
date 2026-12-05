import { describe, expect, it } from 'vitest';
import type { JobScheduler } from '../../src/integrations/scheduler/job-scheduler.ts';
import type { Job } from '../../src/jobs/job.ts';
import { ScheduledJobs } from '../../src/jobs/scheduled-jobs.ts';
import { RecordingLogger } from '../support/recording-logger.ts';

/** A scheduler fake: remembers what was scheduled, and runs a task when told to. */
class FakeScheduler implements JobScheduler {
  readonly scheduled = new Map<string, { cronExpression: string; task: () => Promise<void> }>();
  stopped = false;

  schedule(name: string, cronExpression: string, task: () => Promise<void>): void {
    this.scheduled.set(name, { cronExpression, task });
  }

  stopAll(): Promise<void> {
    this.stopped = true;
    return Promise.resolve();
  }

  runNow(name: string): Promise<void> {
    const entry = this.scheduled.get(name);
    if (entry === undefined) {
      throw new Error(`${name} was not scheduled`);
    }
    return entry.task();
  }
}

function job(name: string, run: () => Promise<void>): Job {
  return { name, schedule: '*/5 * * * *', run };
}

describe('ScheduledJobs (DECISIONS A2.6)', () => {
  it('AVL-1 schedules every job with its own schedule', () => {
    const scheduler = new FakeScheduler();
    const jobs = new ScheduledJobs({
      scheduler,
      jobs: [
        job('first', () => Promise.resolve()),
        { ...job('second', () => Promise.resolve()), schedule: '0 3 * * *' },
      ],
      logger: new RecordingLogger(),
    });

    jobs.start();

    expect([...scheduler.scheduled].map(([name, entry]) => [name, entry.cronExpression])).toEqual([
      ['first', '*/5 * * * *'],
      ['second', '0 3 * * *'],
    ]);
  });

  it('SED-15 logs a failed run at ERROR and lets the job run again next time', async () => {
    const scheduler = new FakeScheduler();
    const logger = new RecordingLogger();
    let runs = 0;
    const failing = job('failing', () => {
      runs += 1;
      return Promise.reject(new Error('database is down'));
    });
    new ScheduledJobs({ scheduler, jobs: [failing], logger }).start();

    await scheduler.runNow('failing');
    await scheduler.runNow('failing');

    expect(runs).toBe(2);
    expect(logger.entriesAt('error')).toEqual([
      expect.objectContaining({
        message: 'A scheduled job failed',
        context: expect.objectContaining({ job: 'failing' }) as unknown,
      }),
      expect.objectContaining({ message: 'A scheduled job failed' }),
    ]);
  });

  it('stops the scheduler when the server stops', async () => {
    const scheduler = new FakeScheduler();
    const jobs = new ScheduledJobs({ scheduler, jobs: [], logger: new RecordingLogger() });

    await jobs.stop();

    expect(scheduler.stopped).toBe(true);
  });
});
