/**
 * A period of time for admin totals and logs (API-31 to API-33). Both ends are included;
 * a missing end means the period is open on that side.
 */
export interface TimePeriod {
  readonly from: Date | null;
  readonly to: Date | null;
}

/** One page of a log, newest first, within a period (API-32, API-33). */
export interface LogPageQuery {
  readonly period: TimePeriod;
  readonly page: number;
}
