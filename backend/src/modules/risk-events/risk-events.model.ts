/** SRS 4.4 RiskEvent.reason: what started the safety check (CLAUDE.md §4 item 5). */
export const RiskEventReason = {
  RISK_THRESHOLD: 'risk_threshold',
  ROUTE_DEVIATION: 'route_deviation',
  JOURNEY_DELAY: 'journey_delay',
} as const;
export type RiskEventReason = (typeof RiskEventReason)[keyof typeof RiskEventReason];

/**
 * SRS 4.4 RiskEvent.outcome of the safety check: pending while the countdown runs, then
 * the user's answer, or no_response when it ran out (FR-5, FR-6).
 */
export const RiskEventOutcome = {
  PENDING: 'pending',
  SAFE: 'safe',
  HELP: 'help',
  NO_RESPONSE: 'no_response',
} as const;
export type RiskEventOutcome = (typeof RiskEventOutcome)[keyof typeof RiskEventOutcome];

/** Journey anomalies always belong to a journey (FR-19). */
export const JOURNEY_REASONS: readonly RiskEventReason[] = [
  RiskEventReason.ROUTE_DEVIATION,
  RiskEventReason.JOURNEY_DELAY,
];

/** Outcomes where the user answered, so the event has a response time. */
export const ANSWERED_OUTCOMES: readonly RiskEventOutcome[] = [
  RiskEventOutcome.SAFE,
  RiskEventOutcome.HELP,
];

/** A risk event and its safety-check outcome, as the phone syncs it (API-11). */
export interface RiskEventInput {
  readonly journeyId: string | null;
  /** Set when the safety check led to an emergency. */
  readonly incidentId: string | null;
  readonly reason: RiskEventReason;
  readonly occurredAt: Date;
  readonly outcome: RiskEventOutcome;
  /** When the user answered (safe or help); null otherwise. */
  readonly respondedAt: Date | null;
}

export interface RiskEvent extends RiskEventInput {
  readonly id: string;
}
