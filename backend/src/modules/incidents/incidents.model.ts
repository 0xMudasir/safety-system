/** SRS 4.4 Incident.trigger: how the emergency started. */
export const IncidentTrigger = {
  MANUAL: 'manual',
  HARDWARE: 'hardware',
  DISCREET: 'discreet',
  RISK: 'risk',
  SAFETY_CHECK: 'safety_check',
} as const;
export type IncidentTrigger = (typeof IncidentTrigger)[keyof typeof IncidentTrigger];

/** SRS 4.4 Evidence.type. Details are typed text only (FR-38, CLAUDE.md §4 item 7). */
export const EvidenceType = {
  LOCATION: 'location',
  TEXT_DETAIL: 'text_detail',
} as const;
export type EvidenceType = (typeof EvidenceType)[keyof typeof EvidenceType];

/** An incident as the phone syncs it (API-12). */
export interface IncidentInput {
  readonly trigger: IncidentTrigger;
  readonly startedAt: Date;
  /** Null while the emergency is active; set once, when the user confirms "I'm safe". */
  readonly endedAt: Date | null;
}

export interface Incident extends IncidentInput {
  readonly id: string;
}

/** An incident with the user it belongs to. */
export interface StoredIncident extends Incident {
  readonly ownerUserId: string;
}

/** The newest location with coordinates recorded during an emergency (FR-24). */
export interface LatestLocation {
  readonly latitude: number;
  readonly longitude: number;
  readonly accuracyMeters: number;
  readonly recordedAt: Date;
}

/** An emergency that hasn't ended, with where the user was last seen (API-21). */
export interface ActiveIncident extends StoredIncident {
  /** Null until the phone syncs a location with coordinates. */
  readonly latestLocation: LatestLocation | null;
}

/**
 * A location captured during the emergency (FR-36). Without a fix from location services
 * it is recorded as unavailable, with no coordinates or accuracy.
 */
export interface LocationEvidenceInput {
  readonly type: typeof EvidenceType.LOCATION;
  readonly locationAvailable: boolean;
  readonly latitude: number | null;
  readonly longitude: number | null;
  readonly accuracyMeters: number | null;
  readonly recordedAt: Date;
}

/** A detail the user typed (FR-38). */
export interface TextDetailInput {
  readonly type: typeof EvidenceType.TEXT_DETAIL;
  readonly text: string;
  readonly recordedAt: Date;
}

/** One piece of evidence as the phone syncs it (API-13). */
export type EvidenceInput = LocationEvidenceInput | TextDetailInput;

export type Evidence = EvidenceInput & {
  readonly id: string;
  readonly incidentId: string;
};

/** Permission for one trusted contact to see one incident (SRS 4.4 IncidentShare, FR-40). */
export interface IncidentShare {
  readonly incidentId: string;
  readonly contactId: string;
  readonly sharedAt: Date;
}

/** One of the user's own incidents, for restore and the privacy overview (API-14). */
export interface OwnIncident extends Incident {
  readonly evidence: readonly Evidence[];
  readonly shares: readonly Omit<IncidentShare, 'incidentId'>[];
}

/** An incident someone shared with the signed-in contact (API-17). */
export interface SharedIncident extends Incident {
  readonly ownerName: string;
  readonly evidence: readonly Evidence[];
}
