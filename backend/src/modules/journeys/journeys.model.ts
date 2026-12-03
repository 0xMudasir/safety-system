/** SRS 4.4 Journey.status. */
export const JourneyStatus = {
  ACTIVE: 'active',
  ENDED: 'ended',
} as const;
export type JourneyStatus = (typeof JourneyStatus)[keyof typeof JourneyStatus];

/**
 * The journey summary the phone syncs (API-10, FR-21). The planned route, the expected
 * arrival and the location trail stay on the phone (CLAUDE.md §4 item 6).
 */
export interface JourneySummary {
  readonly destinationName: string;
  readonly destinationLatitude: number;
  readonly destinationLongitude: number;
  readonly startedAt: Date;
  /** Null while the journey is active; set when the user ends it (FR-14). */
  readonly endedAt: Date | null;
  readonly status: JourneyStatus;
}

export interface Journey extends JourneySummary {
  readonly id: string;
}
