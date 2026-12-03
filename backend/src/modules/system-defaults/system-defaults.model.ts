/**
 * The four safety preferences (SRS 4.4 User, FR-51, BR-2), in their 4.4 units: seconds,
 * metres, minutes and percent. The system defaults have the same shape.
 */
export interface SafetyPreferences {
  readonly safetyCheckTimeoutSeconds: number;
  readonly routeDeviationMeters: number;
  readonly delayThresholdMinutes: number;
  readonly lowBatteryPercent: number;
}
