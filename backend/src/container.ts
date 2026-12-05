import type { Express, Router } from 'express';
import { getAuth } from 'firebase-admin/auth';
import { getMessaging } from 'firebase-admin/messaging';
import { Server } from 'socket.io';
import { buildApp } from './app.ts';
import { API_OPERATIONS } from './api-operations.ts';
import { NodeEnvironment, type AppConfig } from './config/config.ts';
import {
  SIGNALING_HANDSHAKE_QUERY,
  SIGNALING_MAX_MESSAGE_BYTES,
  SIGNALING_PATH,
  TURN_CREDENTIAL_LIFETIME_SECONDS,
} from './config/constants.ts';
import { createAuthentication, type AccountStanding } from './core/auth/authentication.ts';
import type { SecurityEventRecorder } from './core/auth/security-event.ts';
import { createLogger, type Logger } from './core/logging/logger.ts';
import { createApiDocsRouter } from './core/openapi/api-docs.routes.ts';
import { buildOpenApiDocument } from './core/openapi/openapi-document.ts';
import type { AppSocketServer } from './core/realtime/app-socket.ts';
import { createSocketAuthentication } from './core/realtime/socket-authentication.ts';
import { createDatabase, type Database } from './db/database.ts';
import type { QueryRunner } from './db/query-runner.ts';
import type { SignInAccounts } from './integrations/auth/sign-in-accounts.ts';
import type { TokenVerifier } from './integrations/auth/token-verifier.ts';
import { systemClock, type Clock } from './integrations/clock/clock.ts';
import { FcmPushSender } from './integrations/firebase/fcm-push-sender.ts';
import { createFirebaseApp } from './integrations/firebase/firebase-app.ts';
import { FirebaseSignInAccounts } from './integrations/firebase/firebase-sign-in-accounts.ts';
import { FirebaseTokenVerifier } from './integrations/firebase/firebase-token-verifier.ts';
import { DatabaseProbe } from './integrations/health/database-probe.ts';
import type { HealthProbe } from './integrations/health/health-probe.ts';
import { SignalingProbe } from './integrations/health/signaling-probe.ts';
import { TurnServerProbe, turnServerAddressOf } from './integrations/health/turn-server-probe.ts';
import {
  RandomInviteCodeGenerator,
  type InviteCodeGenerator,
} from './integrations/invite-codes/invite-code-generator.ts';
import type { PushSender } from './integrations/push/push-sender.ts';
import { NodeCronScheduler } from './integrations/scheduler/node-cron-scheduler.ts';
import { CoturnCredentialIssuer } from './integrations/turn/coturn-credential-issuer.ts';
import type { TurnCredentialIssuer } from './integrations/turn/turn-credential-issuer.ts';
import { HealthCheckJob } from './jobs/health-check.job.ts';
import { LogRetentionJob } from './jobs/log-retention.job.ts';
import { ScheduledJobs } from './jobs/scheduled-jobs.ts';
import { AdminActivityLogsRepository } from './modules/admin/admin-activity-logs.repository.ts';
import { AdminController } from './modules/admin/admin.controller.ts';
import { createAdminRouter } from './modules/admin/admin.routes.ts';
import { AdminService } from './modules/admin/admin.service.ts';
import { ContactsController } from './modules/contacts/contacts.controller.ts';
import { ContactsRepository } from './modules/contacts/contacts.repository.ts';
import { createContactsRouter } from './modules/contacts/contacts.routes.ts';
import { ContactsService } from './modules/contacts/contacts.service.ts';
import { FailedSyncRequestsRepository } from './modules/failed-sync-requests/failed-sync-requests.repository.ts';
import { FailedSyncRequestsService } from './modules/failed-sync-requests/failed-sync-requests.service.ts';
import { HealthController } from './modules/health/health.controller.ts';
import { createHealthRouter } from './modules/health/health.routes.ts';
import { HealthService } from './modules/health/health.service.ts';
import { EmergencyAlertsController } from './modules/emergency-alerts/emergency-alerts.controller.ts';
import { EmergencyAlertsRepository } from './modules/emergency-alerts/emergency-alerts.repository.ts';
import { createEmergencyAlertsRouter } from './modules/emergency-alerts/emergency-alerts.routes.ts';
import { EmergencyAlertsService } from './modules/emergency-alerts/emergency-alerts.service.ts';
import { EvidenceRepository } from './modules/incidents/evidence.repository.ts';
import { IncidentSharesRepository } from './modules/incidents/incident-shares.repository.ts';
import { IncidentsController } from './modules/incidents/incidents.controller.ts';
import { IncidentsRepository } from './modules/incidents/incidents.repository.ts';
import { createIncidentsRouter } from './modules/incidents/incidents.routes.ts';
import { IncidentsService } from './modules/incidents/incidents.service.ts';
import { UserSafeNotification } from './modules/incidents/user-safe-notification.ts';
import { JourneysController } from './modules/journeys/journeys.controller.ts';
import { JourneysRepository } from './modules/journeys/journeys.repository.ts';
import { createJourneysRouter } from './modules/journeys/journeys.routes.ts';
import { JourneysService } from './modules/journeys/journeys.service.ts';
import { ProfileBackupsController } from './modules/profile-backups/profile-backups.controller.ts';
import { ProfileBackupsRepository } from './modules/profile-backups/profile-backups.repository.ts';
import { createProfileBackupsRouter } from './modules/profile-backups/profile-backups.routes.ts';
import { ProfileBackupsService } from './modules/profile-backups/profile-backups.service.ts';
import { RiskEventsController } from './modules/risk-events/risk-events.controller.ts';
import { RiskEventsRepository } from './modules/risk-events/risk-events.repository.ts';
import { createRiskEventsRouter } from './modules/risk-events/risk-events.routes.ts';
import { RiskEventsService } from './modules/risk-events/risk-events.service.ts';
import { SecurityLogsRepository } from './modules/security-logs/security-logs.repository.ts';
import { SecurityLogsService } from './modules/security-logs/security-logs.service.ts';
import { SystemDefaultsRepository } from './modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from './modules/system-defaults/system-defaults.service.ts';
import { UsersController } from './modules/users/users.controller.ts';
import { UsersRepository } from './modules/users/users.repository.ts';
import { createUsersRouter } from './modules/users/users.routes.ts';
import { UsersService } from './modules/users/users.service.ts';
import { VoiceController } from './modules/voice/voice.controller.ts';
import { VoiceSessionsRepository } from './modules/voice/voice.repository.ts';
import { createVoiceRouter } from './modules/voice/voice.routes.ts';
import { registerVoiceSignaling } from './modules/voice/voice.signaling.ts';
import { VoiceService } from './modules/voice/voice.service.ts';

export interface Container {
  readonly app: Express;
  /** SOS voice signaling; server.ts attaches it to the HTTP server. */
  readonly signaling: AppSocketServer;
  readonly logger: Logger;
  readonly database: Database;
  /** The 5-minute health check and the daily log retention; server.ts starts them. */
  readonly jobs: ScheduledJobs;
}

/** The outside services the modules use. Tests pass fakes (CLAUDE.md §5). */
export interface Integrations {
  readonly inviteCodes: InviteCodeGenerator;
  readonly pushSender: PushSender;
  readonly turnCredentials: TurnCredentialIssuer;
  readonly signInAccounts: SignInAccounts;
  /** One probe per backend component apart from the API (API-30). */
  readonly healthProbes: readonly HealthProbe[];
  readonly clock: Clock;
  readonly logger: Logger;
}

export interface Services {
  readonly usersService: UsersService;
  readonly contactsService: ContactsService;
  readonly journeysService: JourneysService;
  readonly incidentsService: IncidentsService;
  readonly riskEventsService: RiskEventsService;
  readonly emergencyAlertsService: EmergencyAlertsService;
  readonly voiceService: VoiceService;
  readonly profileBackupsService: ProfileBackupsService;
  readonly securityLogsService: SecurityLogsService;
  readonly failedSyncRequestsService: FailedSyncRequestsService;
  readonly healthService: HealthService;
  readonly adminService: AdminService;
}

/** Creates every module service and wires them together. */
export function createServices(database: QueryRunner, integrations: Integrations): Services {
  const systemDefaultsService = new SystemDefaultsService(new SystemDefaultsRepository(database));
  const usersService = new UsersService(
    new UsersRepository(database),
    systemDefaultsService,
    integrations.signInAccounts,
  );
  const contactsService = new ContactsService(
    new ContactsRepository(database),
    usersService,
    integrations.inviteCodes,
  );
  const journeysService = new JourneysService(new JourneysRepository(database), usersService);
  const incidentsService = new IncidentsService({
    incidents: new IncidentsRepository(database),
    evidence: new EvidenceRepository(database),
    shares: new IncidentSharesRepository(database),
    usersService,
    contactsService,
    userSafeNotification: new UserSafeNotification({
      contactsService,
      usersService,
      pushSender: integrations.pushSender,
      logger: integrations.logger,
    }),
  });
  const riskEventsService = new RiskEventsService(
    new RiskEventsRepository(database),
    usersService,
    journeysService,
    incidentsService,
  );
  const emergencyAlertsService = new EmergencyAlertsService({
    alerts: new EmergencyAlertsRepository(database),
    incidentsService,
    contactsService,
    usersService,
    pushSender: integrations.pushSender,
    logger: integrations.logger,
  });
  const voiceService = new VoiceService({
    sessions: new VoiceSessionsRepository(database),
    incidentsService,
    contactsService,
    turnCredentials: integrations.turnCredentials,
  });
  const profileBackupsService = new ProfileBackupsService(new ProfileBackupsRepository(database));
  const securityLogsService = new SecurityLogsService(new SecurityLogsRepository(database));
  const failedSyncRequestsService = new FailedSyncRequestsService(
    new FailedSyncRequestsRepository(database),
  );
  const healthService = new HealthService({
    probes: integrations.healthProbes,
    clock: integrations.clock,
    logger: integrations.logger,
  });
  const adminService = new AdminService({
    activityLogs: new AdminActivityLogsRepository(database),
    usersService,
    signInAccounts: integrations.signInAccounts,
    healthService,
    emergencyAlertsService,
    voiceService,
    failedSyncRequestsService,
    securityLogsService,
    systemDefaultsService,
  });
  return {
    usersService,
    contactsService,
    journeysService,
    incidentsService,
    riskEventsService,
    emergencyAlertsService,
    voiceService,
    profileBackupsService,
    securityLogsService,
    failedSyncRequestsService,
    healthService,
    adminService,
  };
}

/**
 * The routers that need no token: API-01, and in development only the API documentation
 * (MNT-3, DECISIONS D-021).
 */
export function createPublicRouters(
  services: Services,
  nodeEnvironment: NodeEnvironment,
): [Router, ...Router[]] {
  const healthRouter = createHealthRouter(new HealthController(services.healthService));
  return nodeEnvironment === NodeEnvironment.DEVELOPMENT
    ? [healthRouter, createApiDocsRouter(buildOpenApiDocument(API_OPERATIONS))]
    : [healthRouter];
}

/** The routers of the user endpoints; the app mounts them behind requireUser. */
export function createUserRouters(services: Services): Router[] {
  return [
    createUsersRouter(new UsersController(services.usersService)),
    createContactsRouter(new ContactsController(services.contactsService)),
    createJourneysRouter(new JourneysController(services.journeysService)),
    createRiskEventsRouter(new RiskEventsController(services.riskEventsService)),
    createIncidentsRouter(new IncidentsController(services.incidentsService)),
    createEmergencyAlertsRouter(new EmergencyAlertsController(services.emergencyAlertsService)),
    createVoiceRouter(new VoiceController(services.voiceService)),
    createProfileBackupsRouter(new ProfileBackupsController(services.profileBackupsService)),
  ];
}

/** The routers of the admin endpoints; the app mounts them under /admin behind requireAdmin. */
export function createAdminRouters(services: Services): Router[] {
  return [createAdminRouter(new AdminController(services.adminService))];
}

export interface SignalingDependencies {
  readonly voiceService: VoiceService;
  readonly tokenVerifier: TokenVerifier;
  readonly accountStanding: AccountStanding;
  readonly securityEventRecorder: SecurityEventRecorder;
  readonly logger: Logger;
}

/**
 * The Socket.IO server for SOS voice signaling (SRS 5.3). Every connection needs a valid
 * user token; then the voice module handles the signaling events. It is attached to the
 * HTTP server later, so tests can attach it to their own.
 */
export function createSignalingServer(dependencies: SignalingDependencies): AppSocketServer {
  const server: AppSocketServer = new Server({
    path: SIGNALING_PATH,
    serveClient: false,
    maxHttpBufferSize: SIGNALING_MAX_MESSAGE_BYTES,
  });
  server.use(createSocketAuthentication(dependencies));
  registerVoiceSignaling(server, dependencies);
  return server;
}

/**
 * The composition root: the only place that creates services and wires them together.
 * Modules receive what they need through their constructors.
 */
export function createContainer(config: AppConfig): Container {
  const logger = createLogger(config.logLevel);
  const database = createDatabase(config.databaseUrl, logger);
  const firebaseApp = createFirebaseApp(config.firebaseServiceAccountPath);

  const services = createServices(database, {
    inviteCodes: new RandomInviteCodeGenerator(),
    pushSender: new FcmPushSender(getMessaging(firebaseApp)),
    turnCredentials: new CoturnCredentialIssuer({
      sharedSecret: config.turn.sharedSecret,
      urls: config.turn.urls,
      lifetimeSeconds: TURN_CREDENTIAL_LIFETIME_SECONDS,
      clock: systemClock,
    }),
    signInAccounts: new FirebaseSignInAccounts(getAuth(firebaseApp)),
    healthProbes: [
      new DatabaseProbe(database),
      new SignalingProbe(
        `http://127.0.0.1:${String(config.port)}${SIGNALING_PATH}/${SIGNALING_HANDSHAKE_QUERY}`,
      ),
      new TurnServerProbe(turnServerAddressOf(config.turn.urls[0])),
    ],
    clock: systemClock,
    logger,
  });

  const tokenVerifier = new FirebaseTokenVerifier(getAuth(firebaseApp));
  const authentication = createAuthentication({
    tokenVerifier,
    accountStanding: services.usersService,
  });

  const app = buildApp({
    logger,
    authentication,
    securityEventRecorder: services.securityLogsService,
    failedSyncRecorder: services.failedSyncRequestsService,
    adminDashboardOrigin: config.adminDashboardOrigin,
    publicRouters: createPublicRouters(services, config.nodeEnvironment),
    userRouters: createUserRouters(services),
    adminRouters: createAdminRouters(services),
  });

  const signaling = createSignalingServer({
    voiceService: services.voiceService,
    tokenVerifier,
    accountStanding: services.usersService,
    securityEventRecorder: services.securityLogsService,
    logger,
  });

  const jobs = new ScheduledJobs({
    scheduler: new NodeCronScheduler(logger),
    jobs: [
      new HealthCheckJob({ healthService: services.healthService, logger }),
      new LogRetentionJob({
        securityLogsService: services.securityLogsService,
        adminService: services.adminService,
        failedSyncRequestsService: services.failedSyncRequestsService,
        logger,
      }),
    ],
    logger,
  });

  return { app, signaling, logger, database, jobs };
}
