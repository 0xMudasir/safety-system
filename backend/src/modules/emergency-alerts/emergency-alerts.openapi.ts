import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { latestLocationResponse, timestampResponse } from '../../core/openapi/response-fields.ts';
import { AlertChannel, AlertStatus } from './emergency-alerts.model.ts';
import {
  listIncidentAlertsRequest,
  postPushAlertsRequest,
  putSmsAlertRequest,
} from './emergency-alerts.schemas.ts';

const TAG = 'Emergency alerts';

const alertResponse = z.strictObject({
  id: z.uuid(),
  incidentId: z.uuid(),
  trustedContactId: z.uuid(),
  channel: z.enum(AlertChannel),
  status: z.enum(AlertStatus),
  attemptCount: z.int(),
  lastAttemptAt: timestampResponse.nullable(),
  failureReason: z.string().nullable(),
  createdAt: timestampResponse,
});

/** API-18 to API-21 (MNT-3). */
export const emergencyAlertsOperations: readonly ApiOperation[] = [
  {
    id: 'API-18',
    method: HttpMethod.POST,
    path: ApiRoute.INCIDENT_ALERTS,
    summary: 'Send push alerts to the contacts selected for SOS sharing',
    tag: TAG,
    access: ApiAccess.USER,
    request: postPushAlertsRequest,
    success: {
      status: HttpStatus.OK,
      description:
        'Where the alert to each contact stands: their push alert, or the synced SMS alert ' +
        'that already reached them (no push then). 400 NO_SELECTED_CONTACTS: none.',
      body: z.array(
        z.strictObject({
          trustedContactId: z.uuid(),
          emergencyAlertId: z.uuid(),
          status: z.enum(AlertStatus),
        }),
      ),
    },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-19',
    method: HttpMethod.PUT,
    path: ApiRoute.EMERGENCY_ALERT,
    summary: 'Sync the status of an SMS alert the phone sent',
    tag: TAG,
    access: ApiAccess.USER,
    request: putSmsAlertRequest,
    success: { status: HttpStatus.OK, description: 'The alert.', body: alertResponse },
  },
  {
    id: 'API-20',
    method: HttpMethod.GET,
    path: ApiRoute.INCIDENT_ALERTS,
    summary: 'List the alerts of an incident',
    tag: TAG,
    access: ApiAccess.USER,
    request: listIncidentAlertsRequest,
    success: { status: HttpStatus.OK, description: 'The alerts.', body: z.array(alertResponse) },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-21',
    method: HttpMethod.GET,
    path: ApiRoute.EMERGENCIES,
    summary: 'List the active emergencies of users who chose the signed-in contact',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'The emergencies, each with its latest location only.',
      body: z.array(
        z.strictObject({
          userName: z.string(),
          incidentId: z.uuid(),
          startedAt: timestampResponse,
          latestLocation: latestLocationResponse.nullable(),
        }),
      ),
    },
  },
];
