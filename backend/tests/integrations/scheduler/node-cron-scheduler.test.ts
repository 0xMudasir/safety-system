import { validate } from 'node-cron';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { JobSchedule } from '../../../src/config/constants.ts';
import { NodeCronScheduler } from '../../../src/integrations/scheduler/node-cron-scheduler.ts';
import { RecordingLogger } from '../../support/recording-logger.ts';

/** node-cron's six-field form, with seconds: every second. */
const EVERY_SECOND = '* * * * * *';

let scheduler: NodeCronScheduler;

beforeEach(() => {
  scheduler = new NodeCronScheduler(new RecordingLogger());
});

afterEach(async () => {
  await scheduler.stopAll();
});

describe('NodeCronScheduler (DECISIONS A2.6)', () => {
  it.each(Object.entries(JobSchedule))(
    'AVL-1 the %s schedule is a valid cron expression',
    (_name, schedule) => {
      expect(validate(schedule)).toBe(true);
    },
  );

  it('AVL-1 runs a task on its schedule, and never again once stopped', async () => {
    let runs = 0;
    scheduler.schedule('counting', EVERY_SECOND, () => {
      runs += 1;
      return Promise.resolve();
    });

    await vi.waitFor(
      () => {
        expect(runs).toBeGreaterThan(0);
      },
      { timeout: 3000, interval: 50 },
    );
    await scheduler.stopAll();
    const runsWhenStopped = runs;
    await new Promise((resolve) => setTimeout(resolve, 1500));

    expect(runs).toBe(runsWhenStopped);
  });
});
