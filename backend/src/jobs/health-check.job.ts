import { JobSchedule } from '../config/constants.ts';
import type { Logger } from '../core/logging/logger.ts';
import type { HealthService } from '../modules/health/health.service.ts';
import type { Job } from './job.ts';

export interface HealthCheckJobDependencies {
  readonly healthService: Pick<HealthService, 'checkComponents'>;
  readonly logger: Logger;
}

/**
 * AVL-1: checks the API, database, signaling and TURN server every 5 minutes. Each check
 * writes one INFO line with every component's status, so uptime is the share of checks
 * with the component up. A component that is down is also logged at ERROR (SED-17).
 */
export class HealthCheckJob implements Job {
  readonly name = 'health-check';
  readonly schedule = JobSchedule.HEALTH_CHECK;
  private readonly healthService: Pick<HealthService, 'checkComponents'>;
  private readonly logger: Logger;

  constructor({ healthService, logger }: HealthCheckJobDependencies) {
    this.healthService = healthService;
    this.logger = logger;
  }

  async run(): Promise<void> {
    const health = await this.healthService.checkComponents();
    this.logger.info('Health check finished', {
      components: Object.fromEntries(
        health.components.map((component) => [component.name, component.status]),
      ),
    });
  }
}
