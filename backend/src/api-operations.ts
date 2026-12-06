import type { ApiOperation } from './core/openapi/api-operation.ts';
import { adminOperations } from './modules/admin/admin.openapi.ts';
import { contactsOperations } from './modules/contacts/contacts.openapi.ts';
import { emergencyAlertsOperations } from './modules/emergency-alerts/emergency-alerts.openapi.ts';
import { healthOperations } from './modules/health/health.openapi.ts';
import { incidentsOperations } from './modules/incidents/incidents.openapi.ts';
import { journeysOperations } from './modules/journeys/journeys.openapi.ts';
import { profileBackupsOperations } from './modules/profile-backups/profile-backups.openapi.ts';
import { riskEventsOperations } from './modules/risk-events/risk-events.openapi.ts';
import { usersOperations } from './modules/users/users.openapi.ts';
import { voiceOperations } from './modules/voice/voice.openapi.ts';

/** Every endpoint: SRS 5.3's API-01 to API-35, and API-36 added in F9 (D-031), by module (MNT-3). */
export const API_OPERATIONS: readonly ApiOperation[] = [
  ...healthOperations,
  ...usersOperations,
  ...contactsOperations,
  ...journeysOperations,
  ...riskEventsOperations,
  ...incidentsOperations,
  ...emergencyAlertsOperations,
  ...voiceOperations,
  ...profileBackupsOperations,
  ...adminOperations,
];
