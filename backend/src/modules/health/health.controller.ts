import type { Request, Response } from 'express';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { HealthService } from './health.service.ts';

export class HealthController {
  private readonly healthService: HealthService;

  constructor(healthService: HealthService) {
    this.healthService = healthService;
  }

  /** API-01 GET /health → 200 { status: "ok" } */
  getHealth = (_request: Request, response: Response): void => {
    response.status(HttpStatus.OK).json(this.healthService.getReport());
  };
}
