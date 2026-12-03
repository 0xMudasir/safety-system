/** SecurityLog event types (SRS 4.4 SecurityLog, CLAUDE.md §4 item 12). */
export const SecurityEventType = {
  /** 401: the sign-in token is missing, invalid or expired, or the email is unverified. */
  INVALID_TOKEN: 'invalid_token',
  /** 403: a suspended account, a non-admin on an admin route, or another user's record. */
  UNAUTHORIZED_REQUEST: 'unauthorized_request',
} as const;
export type SecurityEventType = (typeof SecurityEventType)[keyof typeof SecurityEventType];

/** One rejected request, as the security log stores it: never a body, token or location. */
export interface SecurityEvent {
  readonly type: SecurityEventType;
  /** The account behind a verified token; undefined when the token was missing or refused. */
  readonly userId: string | undefined;
  /** Method and path, for example "GET /api/v1/contacts". */
  readonly endpoint: string;
}

/** Stores security events (SEC-8). The security-logs module implements it. */
export interface SecurityEventRecorder {
  record(event: SecurityEvent): Promise<void>;
}
