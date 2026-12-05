import { z } from 'zod';

/** The four safety preferences, or the system defaults (BR-2): seconds, metres, minutes, %. */
export const safetyPreferencesResponse = z.strictObject({
  safetyCheckTimeoutSeconds: z.int(),
  routeDeviationMeters: z.int(),
  delayThresholdMinutes: z.int(),
  lowBatteryPercent: z.int(),
});
