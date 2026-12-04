/** SRS 4.4 VoiceSession.outcome: whether the session connected. */
export const VoiceSessionOutcome = {
  CONNECTED: 'connected',
  FAILED: 'failed',
} as const;
export type VoiceSessionOutcome = (typeof VoiceSessionOutcome)[keyof typeof VoiceSessionOutcome];

/** A voice session as the phone syncs it (API-23). Never any audio (PRV-2). */
export interface VoiceSessionInput {
  readonly incidentId: string;
  readonly startedAt: Date;
  readonly endedAt: Date | null;
  readonly outcome: VoiceSessionOutcome;
}

/** SRS 4.4 VoiceSession: one session's outcome, for admin totals. */
export interface VoiceSession extends VoiceSessionInput {
  readonly id: string;
  /** The user who started the session and synced it. */
  readonly startedBy: string;
}

/**
 * The Socket.IO events of SOS voice signaling (SRS 5.3 Voice Signaling). A client sends
 * them; the server passes join and leave on to the other participants, and offers,
 * answers and ICE candidates to the one participant they are addressed to.
 */
export const SignalingEvent = {
  JOIN: 'join',
  OFFER: 'offer',
  ANSWER: 'answer',
  ICE_CANDIDATE: 'ice-candidate',
  LEAVE: 'leave',
} as const;
export type SignalingEvent = (typeof SignalingEvent)[keyof typeof SignalingEvent];

/** One participant's connection in a voice session; signals are addressed to its peerId. */
export interface VoicePeer {
  readonly peerId: string;
  readonly userId: string;
}

/** API-31: how many voice sessions connected and how many failed (FR-33). */
export type VoiceSessionTotals = Readonly<Record<VoiceSessionOutcome, number>>;
