import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { LogPageQuery, TimePeriod } from '../../core/time-period.ts';
import type { SignInAccounts } from '../../integrations/auth/sign-in-accounts.ts';
import type { EmergencyAlertsService } from '../emergency-alerts/emergency-alerts.service.ts';
import type { FailedSyncRequestsService } from '../failed-sync-requests/failed-sync-requests.service.ts';
import type { HealthService, SystemHealth } from '../health/health.service.ts';
import type { SecurityLogEntry } from '../security-logs/security-logs.model.ts';
import type { SecurityLogsService } from '../security-logs/security-logs.service.ts';
import type { SafetyPreferences } from '../system-defaults/system-defaults.model.ts';
import type { SystemDefaultsService } from '../system-defaults/system-defaults.service.ts';
import { AccountStatus, type AdminUserQuery, type AdminUserView } from '../users/users.model.ts';
import type { UsersService } from '../users/users.service.ts';
import type { VoiceService } from '../voice/voice.service.ts';
import type { AdminActivityLogsRepository } from './admin-activity-logs.repository.ts';
import { AdminAction, type AdminActivityEntry, type AdminStats } from './admin.model.ts';

export interface AdminServiceDependencies {
  readonly activityLogs: AdminActivityLogsRepository;
  readonly usersService: UsersService;
  readonly signInAccounts: SignInAccounts;
  readonly healthService: HealthService;
  readonly emergencyAlertsService: EmergencyAlertsService;
  readonly voiceService: VoiceService;
  readonly failedSyncRequestsService: FailedSyncRequestsService;
  readonly securityLogsService: SecurityLogsService;
  readonly systemDefaultsService: SystemDefaultsService;
}

/**
 * The admin operations (API-27 to API-35; SRS 2.2 Administrator). Each method but
 * deleteExpiredActivityLogs (the retention job's) is one admin action: it is written to the
 * activity log first, so no action happens without an entry (SED-9), and then carried out
 * by the module that owns the data. Admins only ever
 * get account details with masked phone numbers, totals and logs: no locations, journeys,
 * incident details, contacts or voice (PRV-1, CON-15).
 */
export class AdminService {
  private readonly dependencies: AdminServiceDependencies;

  constructor(dependencies: AdminServiceDependencies) {
    this.dependencies = dependencies;
  }

  /** API-27: one page of users, with masked phone numbers. */
  async listUsers(adminId: string, query: AdminUserQuery): Promise<AdminUserView[]> {
    await this.record(adminId, AdminAction.VIEW_USERS);
    return this.dependencies.usersService.listForAdmin(query);
  }

  /** API-28: suspends or reactivates an account (404 for an unknown user). */
  async setAccountStatus(
    adminId: string,
    userId: string,
    accountStatus: AccountStatus,
  ): Promise<AdminUserView> {
    await this.requireUser(userId);
    const action =
      accountStatus === AccountStatus.SUSPENDED
        ? AdminAction.SUSPEND_USER
        : AdminAction.REACTIVATE_USER;
    await this.record(adminId, action, userId);
    const user = await this.dependencies.usersService.setAccountStatus(userId, accountStatus);
    if (user === undefined) {
      throw userNotFound();
    }
    return user;
  }

  /**
   * API-29: deletes the sign-in account, then the user and all their data. A deletion that
   * stops halfway can be repeated: an already deleted sign-in account counts as deleted.
   */
  async deleteUser(adminId: string, userId: string): Promise<void> {
    await this.requireUser(userId);
    await this.record(adminId, AdminAction.DELETE_USER, userId);
    await this.dependencies.signInAccounts.delete(userId);
    await this.dependencies.usersService.deleteUser(userId);
  }

  /** API-30: the status of the API, database, signaling and TURN server (AVL-1). */
  async checkHealth(adminId: string): Promise<SystemHealth> {
    await this.record(adminId, AdminAction.VIEW_HEALTH);
    return this.dependencies.healthService.checkComponents();
  }

  /** API-31: totals of alerts, voice session outcomes and failed sync requests. */
  async getStats(adminId: string, period: TimePeriod): Promise<AdminStats> {
    await this.record(adminId, AdminAction.VIEW_STATS);
    const [alerts, voiceSessions, failedSyncRequests] = await Promise.all([
      this.dependencies.emergencyAlertsService.countTotals(period),
      this.dependencies.voiceService.countOutcomes(period),
      this.dependencies.failedSyncRequestsService.count(period),
    ]);
    return { alerts, voiceSessions, failedSyncRequests };
  }

  /** API-32: one page of the security log of the last 90 days (SEC-8). */
  async listSecurityLogs(adminId: string, query: LogPageQuery): Promise<SecurityLogEntry[]> {
    await this.record(adminId, AdminAction.VIEW_SECURITY_LOGS);
    return this.dependencies.securityLogsService.list(query);
  }

  /** API-33: one page of the admin activity log of the last 90 days, this view included. */
  async listActivityLog(adminId: string, query: LogPageQuery): Promise<AdminActivityEntry[]> {
    await this.record(adminId, AdminAction.VIEW_ACTIVITY_LOG);
    return this.dependencies.activityLogs.list(query);
  }

  /** API-34: the system default settings (BR-2). */
  async getDefaults(adminId: string): Promise<SafetyPreferences> {
    await this.record(adminId, AdminAction.VIEW_DEFAULTS);
    return this.dependencies.systemDefaultsService.getSafetyPreferenceDefaults();
  }

  /** API-35: changes the system default settings (BR-2). */
  async setDefaults(adminId: string, defaults: SafetyPreferences): Promise<SafetyPreferences> {
    await this.record(adminId, AdminAction.CHANGE_DEFAULTS);
    return this.dependencies.systemDefaultsService.setSafetyPreferenceDefaults(defaults, adminId);
  }

  /** The daily retention job, not an admin action: deletes entries older than `days`. */
  deleteExpiredActivityLogs(days: number): Promise<number> {
    return this.dependencies.activityLogs.deleteExpired(days);
  }

  private async requireUser(userId: string): Promise<void> {
    if (!(await this.dependencies.usersService.exists(userId))) {
      throw userNotFound();
    }
  }

  private record(
    adminId: string,
    action: AdminAction,
    targetUserId: string | null = null,
  ): Promise<void> {
    return this.dependencies.activityLogs.insert(adminId, action, targetUserId);
  }
}

function userNotFound(): AppError {
  return new AppError(ErrorCode.NOT_FOUND, ErrorMessage.USER_NOT_FOUND);
}
