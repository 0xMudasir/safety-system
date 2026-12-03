import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import {
  EvidenceType,
  type Evidence,
  type EvidenceInput,
  type LatestLocation,
} from './incidents.model.ts';

/** The columns of each evidence type; the database keeps the others empty (DECISIONS D-011). */
const evidenceRow = z.discriminatedUnion('type', [
  z.object({
    id: z.string(),
    incident_id: z.string(),
    type: z.literal(EvidenceType.LOCATION),
    location_available: z.boolean(),
    latitude: z.number().nullable(),
    longitude: z.number().nullable(),
    accuracy_meters: z.number().nullable(),
    recorded_at: z.date(),
  }),
  z.object({
    id: z.string(),
    incident_id: z.string(),
    type: z.literal(EvidenceType.TEXT_DETAIL),
    text: z.string(),
    recorded_at: z.date(),
  }),
]);

const incidentIdRow = z.object({ incident_id: z.string() });

/** A location with coordinates: the database sets all three when one is available. */
const latestLocationRow = z.object({
  incident_id: z.string(),
  latitude: z.number(),
  longitude: z.number(),
  accuracy_meters: z.number(),
  recorded_at: z.date(),
});

function toEvidence(row: z.output<typeof evidenceRow>): Evidence {
  if (row.type === EvidenceType.TEXT_DETAIL) {
    return {
      id: row.id,
      incidentId: row.incident_id,
      type: row.type,
      text: row.text,
      recordedAt: row.recorded_at,
    };
  }
  return {
    id: row.id,
    incidentId: row.incident_id,
    type: row.type,
    locationAvailable: row.location_available,
    latitude: row.latitude,
    longitude: row.longitude,
    accuracyMeters: row.accuracy_meters,
    recordedAt: row.recorded_at,
  };
}

/** SQL for the evidence table (SRS 4.4 Evidence). */
export class EvidenceRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async findById(id: string): Promise<Evidence | undefined> {
    const row = await this.database.one(sql`SELECT * FROM evidence WHERE id = ${id}`, evidenceRow);
    return row && toEvidence(row);
  }

  /** The incident this evidence belongs to, if the evidence exists. */
  async findIncidentId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`SELECT incident_id FROM evidence WHERE id = ${id}`,
      incidentIdRow,
    );
    return row?.incident_id;
  }

  /**
   * Stores the evidence. Evidence is a record of what happened and never changes, so a
   * resend leaves the stored evidence as it is (BR-13).
   */
  async create(incidentId: string, id: string, evidence: EvidenceInput): Promise<void> {
    const location = evidence.type === EvidenceType.LOCATION ? evidence : undefined;
    const text = evidence.type === EvidenceType.TEXT_DETAIL ? evidence.text : null;
    await this.database.execute(sql`
      INSERT INTO evidence (
        id, incident_id, type, location_available, latitude, longitude, accuracy_meters, text,
        recorded_at
      ) VALUES (
        ${id}, ${incidentId}, ${evidence.type}, ${location?.locationAvailable ?? null},
        ${location?.latitude ?? null}, ${location?.longitude ?? null},
        ${location?.accuracyMeters ?? null}, ${text}, ${evidence.recordedAt}
      )
      ON CONFLICT (id) DO NOTHING
    `);
  }

  /** The evidence of all the user's incidents, oldest first. */
  async listByUser(userId: string): Promise<Evidence[]> {
    const rows = await this.database.many(
      sql`
        SELECT evidence.* FROM evidence
        JOIN incidents ON incidents.id = evidence.incident_id
        WHERE incidents.user_id = ${userId}
        ORDER BY evidence.recorded_at, evidence.id
      `,
      evidenceRow,
    );
    return rows.map(toEvidence);
  }

  /** The evidence of the incidents shared through any of these links, oldest first. */
  async listSharedThrough(linkIds: readonly string[]): Promise<Evidence[]> {
    const rows = await this.database.many(
      sql`
        SELECT * FROM evidence
        WHERE incident_id IN (
          SELECT incident_id FROM incident_shares
          WHERE trusted_contact_id = ANY(${linkIds}::uuid[])
        )
        ORDER BY recorded_at, id
      `,
      evidenceRow,
    );
    return rows.map(toEvidence);
  }

  /**
   * The newest location with coordinates of each of these incidents, by incident ID. A
   * location recorded as unavailable is skipped, so the last known one is kept (FR-24).
   */
  async findLatestLocations(incidentIds: readonly string[]): Promise<Map<string, LatestLocation>> {
    const rows = await this.database.many(
      sql`
        SELECT DISTINCT ON (incident_id)
          incident_id, latitude, longitude, accuracy_meters, recorded_at
        FROM evidence
        WHERE incident_id = ANY(${incidentIds}::uuid[])
          AND type = ${EvidenceType.LOCATION}
          AND location_available
        ORDER BY incident_id, recorded_at DESC, id DESC
      `,
      latestLocationRow,
    );
    return new Map(
      rows.map((row) => [
        row.incident_id,
        {
          latitude: row.latitude,
          longitude: row.longitude,
          accuracyMeters: row.accuracy_meters,
          recordedAt: row.recorded_at,
        },
      ]),
    );
  }
}
