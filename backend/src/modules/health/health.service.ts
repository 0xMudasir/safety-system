/** Values of the `status` field of API-01. */
export const HealthStatus = {
  OK: 'ok',
} as const;
export type HealthStatus = (typeof HealthStatus)[keyof typeof HealthStatus];

export interface HealthReport {
  readonly status: HealthStatus;
}

/** Reports that the backend service is running (API-01, AVL-1). */
export class HealthService {
  getReport(): HealthReport {
    return { status: HealthStatus.OK };
  }
}
