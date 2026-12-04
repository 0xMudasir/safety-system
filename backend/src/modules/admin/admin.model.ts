import type { AlertTotals } from '../emergency-alerts/emergency-alerts.model.ts';
import type { VoiceSessionTotals } from '../voice/voice.model.ts';

/**
 * What an admin did, as the activity log stores it (SRS 4.4 AdminActivityLog, SED-9).
 * Every admin endpoint is one action, reads included: "all admin actions are recorded".
 */
export const AdminAction = {
  VIEW_USERS: 'view_users',
  SUSPEND_USER: 'suspend_user',
  REACTIVATE_USER: 'reactivate_user',
  DELETE_USER: 'delete_user',
  VIEW_HEALTH: 'view_health',
  VIEW_STATS: 'view_stats',
  VIEW_SECURITY_LOGS: 'view_security_logs',
  VIEW_ACTIVITY_LOG: 'view_activity_log',
  VIEW_DEFAULTS: 'view_defaults',
  CHANGE_DEFAULTS: 'change_defaults',
} as const;
export type AdminAction = (typeof AdminAction)[keyof typeof AdminAction];

/** One admin activity log entry (API-33). */
export interface AdminActivityEntry {
  readonly id: string;
  readonly adminId: string;
  readonly action: AdminAction;
  /** The user acted on; null for actions on no single user. */
  readonly targetUserId: string | null;
  readonly performedAt: Date;
}

/** API-31: totals only, never who or where (PRV-1). */
export interface AdminStats {
  readonly alerts: AlertTotals;
  readonly voiceSessions: VoiceSessionTotals;
  readonly failedSyncRequests: number;
}
