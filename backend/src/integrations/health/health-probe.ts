/** The backend components whose health API-30 reports (AVL-1). */
export const HealthComponent = {
  API: 'api',
  DATABASE: 'database',
  SIGNALING: 'signaling',
  TURN: 'turn',
} as const;
export type HealthComponent = (typeof HealthComponent)[keyof typeof HealthComponent];

/** Checks one component the way its clients reach it. */
export interface HealthProbe {
  readonly component: HealthComponent;
  /** Resolves when the component answers; rejects when it doesn't. */
  check(): Promise<void>;
}
