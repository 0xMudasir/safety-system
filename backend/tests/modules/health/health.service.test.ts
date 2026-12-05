import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { HEALTH_CHECK_TIMEOUT_MILLISECONDS } from '../../../src/config/constants.ts';
import { HealthComponent } from '../../../src/integrations/health/health-probe.ts';
import { HealthService } from '../../../src/modules/health/health.service.ts';
import { FixedClock } from '../../support/fixed-clock.ts';
import { FakeHealthProbe } from '../../support/health/fake-health-probe.ts';
import { RecordingLogger } from '../../support/recording-logger.ts';

const NOW = new Date('2026-12-04T09:00:00.000Z');

let database: FakeHealthProbe;
let signaling: FakeHealthProbe;
let turn: FakeHealthProbe;
let logger: RecordingLogger;
let service: HealthService;

beforeEach(() => {
  database = new FakeHealthProbe(HealthComponent.DATABASE);
  signaling = new FakeHealthProbe(HealthComponent.SIGNALING);
  turn = new FakeHealthProbe(HealthComponent.TURN);
  logger = new RecordingLogger();
  service = new HealthService({
    probes: [database, signaling, turn],
    clock: new FixedClock(NOW),
    logger,
  });
});

afterEach(() => {
  vi.useRealTimers();
});

describe('HealthService', () => {
  it('API-01 reports status ok while the backend is running', () => {
    expect(service.getReport()).toEqual({ status: 'ok' });
  });

  it('API-30 AVL-1 reports the API, database, signaling and TURN server as up', async () => {
    expect(await service.checkComponents()).toEqual({
      checkedAt: NOW,
      components: [
        { name: 'api', status: 'up' },
        { name: 'database', status: 'up' },
        { name: 'signaling', status: 'up' },
        { name: 'turn', status: 'up' },
      ],
    });
    expect(logger.entries).toEqual([]);
  });

  it('API-30 SED-17 reports a component that fails its check as down, and logs it at ERROR', async () => {
    turn.state = 'down';

    const health = await service.checkComponents();

    expect(health.components).toContainEqual({ name: 'turn', status: 'down' });
    expect(health.components).toContainEqual({ name: 'database', status: 'up' });
    expect(logger.entries).toEqual([
      expect.objectContaining({
        level: 'error',
        message: 'A component failed its health check',
        context: expect.objectContaining({ component: 'turn' }) as unknown,
      }),
    ]);
  });

  it('API-30 reports a component that does not answer in time as down', async () => {
    vi.useFakeTimers();
    database.state = 'hanging';

    const checking = service.checkComponents();
    await vi.advanceTimersByTimeAsync(HEALTH_CHECK_TIMEOUT_MILLISECONDS);

    expect((await checking).components).toContainEqual({ name: 'database', status: 'down' });
  });
});
