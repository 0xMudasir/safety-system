import { describe, expect, it } from 'vitest';
import { HealthComponent } from '../../src/integrations/health/health-probe.ts';
import { HealthCheckJob } from '../../src/jobs/health-check.job.ts';
import { HealthService } from '../../src/modules/health/health.service.ts';
import { FixedClock } from '../support/fixed-clock.ts';
import { FakeHealthProbe } from '../support/health/fake-health-probe.ts';
import { RecordingLogger } from '../support/recording-logger.ts';

function buildJob(turnState: FakeHealthProbe['state']): {
  job: HealthCheckJob;
  logger: RecordingLogger;
} {
  const logger = new RecordingLogger();
  const turn = new FakeHealthProbe(HealthComponent.TURN);
  turn.state = turnState;
  const healthService = new HealthService({
    probes: [new FakeHealthProbe(HealthComponent.DATABASE), turn],
    clock: new FixedClock(new Date('2026-12-04T09:00:00.000Z')),
    logger,
  });
  return { job: new HealthCheckJob({ healthService, logger }), logger };
}

describe('HealthCheckJob (AVL-1, SED-17)', () => {
  it('AVL-1 runs every 5 minutes', () => {
    expect(buildJob('up').job.schedule).toBe('*/5 * * * *');
  });

  it('AVL-1 writes one INFO line with the status of every component', async () => {
    const { job, logger } = buildJob('up');

    await job.run();

    expect(logger.entries).toEqual([
      {
        level: 'info',
        message: 'Health check finished',
        context: { components: { api: 'up', database: 'up', turn: 'up' } },
      },
    ]);
  });

  it('SED-17 records a component that is down, and logs it at ERROR', async () => {
    const { job, logger } = buildJob('down');

    await job.run();

    expect(logger.entriesAt('error')).toEqual([
      expect.objectContaining({ message: 'A component failed its health check' }),
    ]);
    expect(logger.entriesAt('info')).toEqual([
      expect.objectContaining({
        context: { components: { api: 'up', database: 'up', turn: 'down' } },
      }),
    ]);
  });
});
