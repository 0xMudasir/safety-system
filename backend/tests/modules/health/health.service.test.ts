import { describe, expect, it } from 'vitest';
import { HealthService } from '../../../src/modules/health/health.service.ts';

describe('HealthService', () => {
  it('API-01 reports status ok while the backend is running', () => {
    expect(new HealthService().getReport()).toEqual({ status: 'ok' });
  });
});
