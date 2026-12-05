import { HEALTH_CHECK_TIMEOUT_MILLISECONDS } from '../../config/constants.ts';
import type { Logger } from '../../core/logging/logger.ts';
import type { Clock } from '../../integrations/clock/clock.ts';
import { HealthComponent, type HealthProbe } from '../../integrations/health/health-probe.ts';

/** Values of the `status` field of API-01. */
export const HealthStatus = {
  OK: 'ok',
} as const;
export type HealthStatus = (typeof HealthStatus)[keyof typeof HealthStatus];

export interface HealthReport {
  readonly status: HealthStatus;
}

/** Whether a component answered its health check (API-30). */
export const ComponentStatus = {
  UP: 'up',
  DOWN: 'down',
} as const;
export type ComponentStatus = (typeof ComponentStatus)[keyof typeof ComponentStatus];

export interface ComponentHealth {
  readonly name: HealthComponent;
  readonly status: ComponentStatus;
}

/** API-30: the status of each backend component, and when it was checked. */
export interface SystemHealth {
  readonly checkedAt: Date;
  readonly components: readonly ComponentHealth[];
}

export interface HealthServiceDependencies {
  /** One probe per component apart from the API itself. */
  readonly probes: readonly HealthProbe[];
  readonly clock: Clock;
  readonly logger: Logger;
}

/** Fails a check that takes longer than the health check timeout. */
async function withinTimeout(check: Promise<void>): Promise<void> {
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<never>((_resolve, reject) => {
    timer = setTimeout(() => {
      reject(new Error('The health check timed out'));
    }, HEALTH_CHECK_TIMEOUT_MILLISECONDS);
  });
  try {
    await Promise.race([check, timeout]);
  } finally {
    clearTimeout(timer);
  }
}

/** Reports whether the backend and its components are running (API-01, API-30, AVL-1). */
export class HealthService {
  private readonly probes: readonly HealthProbe[];
  private readonly clock: Clock;
  private readonly logger: Logger;

  constructor({ probes, clock, logger }: HealthServiceDependencies) {
    this.probes = probes;
    this.clock = clock;
    this.logger = logger;
  }

  /** API-01: answering at all means the backend service is running. */
  getReport(): HealthReport {
    return { status: HealthStatus.OK };
  }

  /**
   * API-30: checks every component at the same time. The API is up, since it is
   * answering; a component that fails or doesn't answer in time is down, logged at ERROR
   * (SED-17).
   */
  async checkComponents(): Promise<SystemHealth> {
    const checkedAt = this.clock.now();
    const components = await Promise.all(this.probes.map((probe) => this.checkComponent(probe)));
    return {
      checkedAt,
      components: [{ name: HealthComponent.API, status: ComponentStatus.UP }, ...components],
    };
  }

  private async checkComponent(probe: HealthProbe): Promise<ComponentHealth> {
    try {
      await withinTimeout(probe.check());
      return { name: probe.component, status: ComponentStatus.UP };
    } catch (error) {
      this.logger.error('A component failed its health check', {
        component: probe.component,
        err: error,
      });
      return { name: probe.component, status: ComponentStatus.DOWN };
    }
  }
}
