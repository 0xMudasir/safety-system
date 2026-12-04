import { randomInt, randomUUID } from 'node:crypto';
import type { QueryRunner } from '../../../src/db/query-runner.ts';
import { sql } from '../../../src/db/sql.ts';

/**
 * Inserts valid rows for the schema tests. Each helper takes overrides, so a test can
 * break exactly one rule. Column names match the database (snake_case).
 */

export const STARTED_AT = new Date('2026-12-03T10:00:00.000Z');
export const LATER = new Date('2026-12-03T10:30:00.000Z');
export const EARLIER = new Date('2026-12-03T09:30:00.000Z');

/** Invite code alphabet of DECISIONS A5.10: no 0/O or 1/I. */
const INVITE_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const INVITE_CODE_LENGTH = 8;

function randomInviteCode(): string {
  return Array.from(
    { length: INVITE_CODE_LENGTH },
    () => INVITE_CODE_ALPHABET[randomInt(INVITE_CODE_ALPHABET.length)],
  ).join('');
}

/** A valid Pakistani mobile number in E.164 format. */
function randomPhoneNumber(): string {
  return `+92300${String(randomInt(1_000_000, 10_000_000))}`;
}

export interface UserRow {
  id: string;
  name: string;
  email: string;
  phone_number: string;
  account_status: string;
  language: string;
  safety_check_timeout_seconds: number | null;
  route_deviation_meters: number | null;
  delay_threshold_minutes: number | null;
  low_battery_percent: number | null;
  fcm_token: string | null;
  platform: string;
  app_version: string;
}

export async function insertUser(
  database: QueryRunner,
  overrides: Partial<UserRow> = {},
): Promise<UserRow> {
  const id = `firebase-uid-${randomUUID()}`;
  const user: UserRow = {
    id,
    name: 'Ayesha Khan',
    email: `${id}@example.com`,
    phone_number: randomPhoneNumber(),
    account_status: 'active',
    language: 'en',
    safety_check_timeout_seconds: null,
    route_deviation_meters: null,
    delay_threshold_minutes: null,
    low_battery_percent: null,
    fcm_token: null,
    platform: 'android',
    app_version: '1.0.0',
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO users (
      id, name, email, phone_number, account_status, language,
      safety_check_timeout_seconds, route_deviation_meters, delay_threshold_minutes,
      low_battery_percent, fcm_token, platform, app_version
    ) VALUES (
      ${user.id}, ${user.name}, ${user.email}, ${user.phone_number}, ${user.account_status},
      ${user.language}, ${user.safety_check_timeout_seconds}, ${user.route_deviation_meters},
      ${user.delay_threshold_minutes}, ${user.low_battery_percent}, ${user.fcm_token},
      ${user.platform}, ${user.app_version}
    )`);
  return user;
}

export async function insertConsent(
  database: QueryRunner,
  userId: string,
  overrides: { profile_backup_enabled?: boolean } = {},
): Promise<void> {
  await database.execute(sql`
    INSERT INTO consents (user_id, onboarding_confirmed_at, profile_backup_enabled)
    VALUES (${userId}, ${STARTED_AT}, ${overrides.profile_backup_enabled ?? false})`);
}

export interface TrustedContactRow {
  id: string;
  owner_user_id: string;
  contact_user_id: string | null;
  contact_name: string;
  phone_number: string;
  status: string;
  sos_sharing: boolean;
  voice_authorized: boolean;
  invite_code: string;
  invited_at: Date;
  accepted_at: Date | null;
}

/** Inserts a pending invite unless the overrides say otherwise. */
export async function insertTrustedContact(
  database: QueryRunner,
  ownerUserId: string,
  overrides: Partial<TrustedContactRow> = {},
): Promise<TrustedContactRow> {
  const contact: TrustedContactRow = {
    id: randomUUID(),
    owner_user_id: ownerUserId,
    contact_user_id: null,
    contact_name: 'Sara Ahmed',
    phone_number: randomPhoneNumber(),
    status: 'invite_pending',
    sos_sharing: true,
    voice_authorized: true,
    invite_code: randomInviteCode(),
    invited_at: STARTED_AT,
    accepted_at: null,
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO trusted_contacts (
      id, owner_user_id, contact_user_id, contact_name, phone_number, status, sos_sharing,
      voice_authorized, invite_code, invited_at, accepted_at
    ) VALUES (
      ${contact.id}, ${contact.owner_user_id}, ${contact.contact_user_id},
      ${contact.contact_name}, ${contact.phone_number}, ${contact.status},
      ${contact.sos_sharing}, ${contact.voice_authorized}, ${contact.invite_code},
      ${contact.invited_at}, ${contact.accepted_at}
    )`);
  return contact;
}

/**
 * Inserts a contact who accepted the invite, as its own user account. The overrides can
 * change the contact's account (for example its push token) and the link (for example
 * SOS sharing).
 */
export async function insertActiveTrustedContact(
  database: QueryRunner,
  ownerUserId: string,
  overrides: { user?: Partial<UserRow>; link?: Partial<TrustedContactRow> } = {},
): Promise<TrustedContactRow> {
  const contactUser = await insertUser(database, { name: 'Sara Ahmed', ...overrides.user });
  return insertTrustedContact(database, ownerUserId, {
    contact_user_id: contactUser.id,
    phone_number: contactUser.phone_number,
    status: 'active',
    accepted_at: LATER,
    ...overrides.link,
  });
}

export interface JourneyRow {
  id: string;
  user_id: string;
  destination_name: string;
  destination_latitude: number;
  destination_longitude: number;
  started_at: Date;
  ended_at: Date | null;
  status: string;
}

export async function insertJourney(
  database: QueryRunner,
  userId: string,
  overrides: Partial<JourneyRow> = {},
): Promise<JourneyRow> {
  const journey: JourneyRow = {
    id: randomUUID(),
    user_id: userId,
    destination_name: 'Air University, Islamabad',
    destination_latitude: 33.7139,
    destination_longitude: 73.0249,
    started_at: STARTED_AT,
    ended_at: null,
    status: 'active',
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO journeys (
      id, user_id, destination_name, destination_latitude, destination_longitude,
      started_at, ended_at, status
    ) VALUES (
      ${journey.id}, ${journey.user_id}, ${journey.destination_name},
      ${journey.destination_latitude}, ${journey.destination_longitude},
      ${journey.started_at}, ${journey.ended_at}, ${journey.status}
    )`);
  return journey;
}

export interface IncidentRow {
  id: string;
  user_id: string;
  trigger: string;
  started_at: Date;
  ended_at: Date | null;
}

export async function insertIncident(
  database: QueryRunner,
  userId: string,
  overrides: Partial<IncidentRow> = {},
): Promise<IncidentRow> {
  const incident: IncidentRow = {
    id: randomUUID(),
    user_id: userId,
    trigger: 'manual',
    started_at: STARTED_AT,
    ended_at: null,
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO incidents (id, user_id, trigger, started_at, ended_at)
    VALUES (
      ${incident.id}, ${incident.user_id}, ${incident.trigger}, ${incident.started_at},
      ${incident.ended_at}
    )`);
  return incident;
}

export interface EvidenceRow {
  id: string;
  incident_id: string;
  type: string;
  latitude: number | null;
  longitude: number | null;
  accuracy_meters: number | null;
  location_available: boolean | null;
  text: string | null;
  recorded_at: Date;
}

/** Inserts a location with a fix unless the overrides say otherwise. */
export async function insertEvidence(
  database: QueryRunner,
  incidentId: string,
  overrides: Partial<EvidenceRow> = {},
): Promise<EvidenceRow> {
  const evidence: EvidenceRow = {
    id: randomUUID(),
    incident_id: incidentId,
    type: 'location',
    latitude: 33.6844,
    longitude: 73.0479,
    accuracy_meters: 12.5,
    location_available: true,
    text: null,
    recorded_at: STARTED_AT,
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO evidence (
      id, incident_id, type, latitude, longitude, accuracy_meters, location_available,
      text, recorded_at
    ) VALUES (
      ${evidence.id}, ${evidence.incident_id}, ${evidence.type}, ${evidence.latitude},
      ${evidence.longitude}, ${evidence.accuracy_meters}, ${evidence.location_available},
      ${evidence.text}, ${evidence.recorded_at}
    )`);
  return evidence;
}

export const TEXT_DETAIL: Partial<EvidenceRow> = {
  type: 'text_detail',
  latitude: null,
  longitude: null,
  accuracy_meters: null,
  location_available: null,
  text: 'A car followed me from the market.',
};

export async function insertIncidentShare(
  database: QueryRunner,
  incidentId: string,
  trustedContactId: string,
): Promise<void> {
  await database.execute(sql`
    INSERT INTO incident_shares (incident_id, trusted_contact_id)
    VALUES (${incidentId}, ${trustedContactId})`);
}

export interface RiskEventRow {
  id: string;
  user_id: string;
  journey_id: string | null;
  incident_id: string | null;
  reason: string;
  occurred_at: Date;
  outcome: string;
  responded_at: Date | null;
}

/** Inserts a pending risk_threshold check unless the overrides say otherwise. */
export async function insertRiskEvent(
  database: QueryRunner,
  userId: string,
  overrides: Partial<RiskEventRow> = {},
): Promise<RiskEventRow> {
  const riskEvent: RiskEventRow = {
    id: randomUUID(),
    user_id: userId,
    journey_id: null,
    incident_id: null,
    reason: 'risk_threshold',
    occurred_at: STARTED_AT,
    outcome: 'pending',
    responded_at: null,
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO risk_events (
      id, user_id, journey_id, incident_id, reason, occurred_at, outcome, responded_at
    ) VALUES (
      ${riskEvent.id}, ${riskEvent.user_id}, ${riskEvent.journey_id},
      ${riskEvent.incident_id}, ${riskEvent.reason}, ${riskEvent.occurred_at},
      ${riskEvent.outcome}, ${riskEvent.responded_at}
    )`);
  return riskEvent;
}

export interface EmergencyAlertRow {
  id: string;
  incident_id: string;
  trusted_contact_id: string;
  channel: string;
  status: string;
  attempt_count: number;
  /** The API-18 request of a push alert; SMS alerts have none. */
  alert_id: string | null;
}

/** Inserts a pending push alert unless the overrides say otherwise. */
export async function insertEmergencyAlert(
  database: QueryRunner,
  incidentId: string,
  trustedContactId: string,
  overrides: Partial<EmergencyAlertRow> = {},
): Promise<EmergencyAlertRow> {
  const channel = overrides.channel ?? 'push';
  const alert: EmergencyAlertRow = {
    id: randomUUID(),
    incident_id: incidentId,
    trusted_contact_id: trustedContactId,
    channel,
    status: 'pending',
    attempt_count: 0,
    alert_id: channel === 'push' ? randomUUID() : null,
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO emergency_alerts (
      id, incident_id, trusted_contact_id, channel, status, attempt_count, alert_id
    ) VALUES (
      ${alert.id}, ${alert.incident_id}, ${alert.trusted_contact_id}, ${alert.channel},
      ${alert.status}, ${alert.attempt_count}, ${alert.alert_id}
    )`);
  return alert;
}

export interface VoiceSessionRow {
  id: string;
  incident_id: string;
  started_by: string;
  started_at: Date;
  ended_at: Date | null;
  outcome: string;
}

export async function insertVoiceSession(
  database: QueryRunner,
  incidentId: string,
  startedBy: string,
  overrides: Partial<VoiceSessionRow> = {},
): Promise<VoiceSessionRow> {
  const session: VoiceSessionRow = {
    id: randomUUID(),
    incident_id: incidentId,
    started_by: startedBy,
    started_at: STARTED_AT,
    ended_at: null,
    outcome: 'connected',
    ...overrides,
  };
  await database.execute(sql`
    INSERT INTO voice_sessions (id, incident_id, started_by, started_at, ended_at, outcome)
    VALUES (
      ${session.id}, ${session.incident_id}, ${session.started_by}, ${session.started_at},
      ${session.ended_at}, ${session.outcome}
    )`);
  return session;
}

export async function insertProfileBackup(
  database: QueryRunner,
  userId: string,
  overrides: { backup_ciphertext?: Buffer; key_derivation_salt?: Buffer } = {},
): Promise<void> {
  const ciphertext = overrides.backup_ciphertext ?? Buffer.from('encrypted-profile');
  const salt = overrides.key_derivation_salt ?? Buffer.alloc(16, 1);
  await database.execute(sql`
    INSERT INTO learned_profile_backups (user_id, backup_ciphertext, key_derivation_salt)
    VALUES (${userId}, ${ciphertext}, ${salt})`);
}

export async function insertSecurityLog(
  database: QueryRunner,
  overrides: { event_type?: string; user_id?: string | null; endpoint?: string } = {},
): Promise<void> {
  const eventType = overrides.event_type ?? 'invalid_token';
  const userId = overrides.user_id ?? null;
  const endpoint = overrides.endpoint ?? 'GET /api/v1/me';
  await database.execute(sql`
    INSERT INTO security_logs (event_type, user_id, endpoint)
    VALUES (${eventType}, ${userId}, ${endpoint})`);
}

export async function insertAdminActivityLog(
  database: QueryRunner,
  overrides: { admin_id?: string; action?: string; target_user_id?: string | null } = {},
): Promise<void> {
  const adminId = overrides.admin_id ?? 'firebase-uid-admin';
  const action = overrides.action ?? 'suspend_user';
  const targetUserId = overrides.target_user_id ?? null;
  await database.execute(sql`
    INSERT INTO admin_activity_logs (admin_id, action, target_user_id)
    VALUES (${adminId}, ${action}, ${targetUserId})`);
}
