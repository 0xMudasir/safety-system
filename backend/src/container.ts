import type { Express, Router } from 'express';
import { getAuth } from 'firebase-admin/auth';
import { getMessaging } from 'firebase-admin/messaging';
import { buildApp } from './app.ts';
import type { AppConfig } from './config/config.ts';
import { createAuthentication } from './core/auth/authentication.ts';
import { createLogger, type Logger } from './core/logging/logger.ts';
import { createDatabase, type Database } from './db/database.ts';
import type { QueryRunner } from './db/query-runner.ts';
import { FcmPushSender } from './integrations/firebase/fcm-push-sender.ts';
import { createFirebaseApp } from './integrations/firebase/firebase-app.ts';
import { FirebaseTokenVerifier } from './integrations/firebase/firebase-token-verifier.ts';
import {
  RandomInviteCodeGenerator,
  type InviteCodeGenerator,
} from './integrations/invite-codes/invite-code-generator.ts';
import type { PushSender } from './integrations/push/push-sender.ts';
import { ContactsController } from './modules/contacts/contacts.controller.ts';
import { ContactsRepository } from './modules/contacts/contacts.repository.ts';
import { createContactsRouter } from './modules/contacts/contacts.routes.ts';
import { ContactsService } from './modules/contacts/contacts.service.ts';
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

export interface Container {
  readonly app: Express;
  readonly logger: Logger;
  readonly database: Database;
}

/** The outside services the modules use. Tests pass fakes (CLAUDE.md §5). */
export interface Integrations {
  readonly inviteCodes: InviteCodeGenerator;
  readonly pushSender: PushSender;
  readonly logger: Logger;
}

export interface Services {
  readonly usersService: UsersService;
  readonly contactsService: ContactsService;
  readonly journeysService: JourneysService;
  readonly incidentsService: IncidentsService;
  readonly riskEventsService: RiskEventsService;
  readonly emergencyAlertsService: EmergencyAlertsService;
  readonly securityLogsService: SecurityLogsService;
}

/** Creates every module service and wires them together. */
export function createServices(database: QueryRunner, integrations: Integrations): Services {
  const systemDefaultsService = new SystemDefaultsService(new SystemDefaultsRepository(database));
  const usersService = new UsersService(new UsersRepository(database), systemDefaultsService);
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
  const securityLogsService = new SecurityLogsService(new SecurityLogsRepository(database));
  return {
    usersService,
    contactsService,
    journeysService,
    incidentsService,
    riskEventsService,
    emergencyAlertsService,
    securityLogsService,
  };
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
  ];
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
    logger,
  });

  const authentication = createAuthentication({
    tokenVerifier: new FirebaseTokenVerifier(getAuth(firebaseApp)),
    accountStanding: services.usersService,
  });

  const app = buildApp({
    logger,
    authentication,
    securityEventRecorder: services.securityLogsService,
    publicRouters: [createHealthRouter(new HealthController(new HealthService()))],
    userRouters: createUserRouters(services),
    adminRouters: [],
  });

  return { app, logger, database };
}
