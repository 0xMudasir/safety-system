/** What a push tells the app on the receiving phone; the app shows matching text. */
export const PushEvent = {
  /** The user's emergency started: the contact should help (FR-22, API-18). */
  EMERGENCY_ALERT: 'emergency_alert',
  /** The user ended the emergency with "I'm safe" (FR-1, API-12). */
  USER_SAFE: 'user_safe',
} as const;
export type PushEvent = (typeof PushEvent)[keyof typeof PushEvent];

/** One push to one phone. The data never holds incident text (SEC-8). */
export interface PushMessage {
  /** The receiving phone's push ID, its Firebase installation ID (users.fcm_token, D-030). */
  readonly deviceToken: string;
  readonly event: PushEvent;
  readonly data: Readonly<Record<string, string>>;
}

/** Sends pushes to phones (FCM in production). Tests use a recording fake. */
export interface PushSender {
  /** Hands the push to the push service; rejects if the service refuses it. */
  send(message: PushMessage): Promise<void>;
}
