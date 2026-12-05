import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { EvidenceType, IncidentTrigger } from './incidents.model.ts';
import {
  incidentShareRequest,
  putEvidenceRequest,
  putIncidentRequest,
} from './incidents.schemas.ts';

const TAG = 'Incidents';

const incidentFields = {
  id: z.uuid(),
  trigger: z.enum(IncidentTrigger),
  startedAt: timestampResponse,
  endedAt: timestampResponse.nullable(),
};

/** A location (with no coordinates when none was available) or a typed detail (FR-36, FR-38). */
const evidenceResponse = z.discriminatedUnion('type', [
  z.strictObject({
    id: z.uuid(),
    incidentId: z.uuid(),
    type: z.literal(EvidenceType.LOCATION),
    locationAvailable: z.boolean(),
    latitude: z.number().nullable(),
    longitude: z.number().nullable(),
    accuracyMeters: z.number().nullable(),
    recordedAt: timestampResponse,
  }),
  z.strictObject({
    id: z.uuid(),
    incidentId: z.uuid(),
    type: z.literal(EvidenceType.TEXT_DETAIL),
    text: z.string(),
    recordedAt: timestampResponse,
  }),
]);

/** API-12 to API-17 (MNT-3). */
export const incidentsOperations: readonly ApiOperation[] = [
  {
    id: 'API-12',
    method: HttpMethod.PUT,
    path: ApiRoute.INCIDENT,
    summary: 'Sync an incident',
    tag: TAG,
    access: ApiAccess.USER,
    request: putIncidentRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The incident.',
      body: z.strictObject(incidentFields),
    },
  },
  {
    id: 'API-13',
    method: HttpMethod.PUT,
    path: ApiRoute.INCIDENT_EVIDENCE,
    summary: 'Sync one piece of evidence: a location or a typed detail',
    tag: TAG,
    access: ApiAccess.USER,
    request: putEvidenceRequest,
    success: { status: HttpStatus.OK, description: 'The evidence.', body: evidenceResponse },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-14',
    method: HttpMethod.GET,
    path: ApiRoute.INCIDENTS,
    summary: 'List the own incidents, with their evidence and shares',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'The incidents.',
      body: z.array(
        z.strictObject({
          ...incidentFields,
          evidence: z.array(evidenceResponse),
          shares: z.array(z.strictObject({ contactId: z.uuid(), sharedAt: timestampResponse })),
        }),
      ),
    },
  },
  {
    id: 'API-15',
    method: HttpMethod.PUT,
    path: ApiRoute.INCIDENT_SHARE,
    summary: 'Share an incident with an active trusted contact',
    tag: TAG,
    access: ApiAccess.USER,
    request: incidentShareRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The share.',
      body: z.strictObject({
        incidentId: z.uuid(),
        contactId: z.uuid(),
        sharedAt: timestampResponse,
      }),
    },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-16',
    method: HttpMethod.DELETE,
    path: ApiRoute.INCIDENT_SHARE,
    summary: 'Stop sharing an incident with a contact',
    tag: TAG,
    access: ApiAccess.USER,
    request: incidentShareRequest,
    success: { status: HttpStatus.NO_CONTENT, description: 'No longer shared.' },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-17',
    method: HttpMethod.GET,
    path: ApiRoute.SHARED_INCIDENTS,
    summary: 'List the incidents shared with the signed-in contact',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'The shared incidents, read only.',
      body: z.array(
        z.strictObject({
          ...incidentFields,
          ownerName: z.string(),
          evidence: z.array(evidenceResponse),
        }),
      ),
    },
  },
];
