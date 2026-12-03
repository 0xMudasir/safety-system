import { describe, expect, it } from 'vitest';
import { withDefaults } from '../../../src/modules/users/users.service.ts';

const DEFAULTS = {
  safetyCheckTimeoutSeconds: 60,
  routeDeviationMeters: 100,
  delayThresholdMinutes: 10,
  lowBatteryPercent: 15,
};

describe('withDefaults (BR-2)', () => {
  it('BR-2 gives the system default for every preference the user has not set', () => {
    const own = {
      safetyCheckTimeoutSeconds: null,
      routeDeviationMeters: null,
      delayThresholdMinutes: null,
      lowBatteryPercent: null,
    };

    expect(withDefaults(own, DEFAULTS)).toEqual(DEFAULTS);
  });

  it('BR-2 keeps the user’s own value wherever one is set', () => {
    const own = {
      safetyCheckTimeoutSeconds: 30,
      routeDeviationMeters: null,
      delayThresholdMinutes: 45,
      lowBatteryPercent: null,
    };

    expect(withDefaults(own, DEFAULTS)).toEqual({
      safetyCheckTimeoutSeconds: 30,
      routeDeviationMeters: 100,
      delayThresholdMinutes: 45,
      lowBatteryPercent: 15,
    });
  });
});
