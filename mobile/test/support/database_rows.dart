import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

/// Rows for database tests, with the fields a test doesn't care about filled in.
const testUserId = 'user-1';
const testPhoneNumber = '+923001234567';
final testTime = DateTime.utc(2026, 12, 5, 9, 30);

UsersCompanion aUser({
  String id = testUserId,
  AppLanguage language = AppLanguage.english,
  int safetyCheckTimeoutSeconds = 60,
}) => UsersCompanion.insert(
  id: id,
  name: 'Ayesha Khan',
  email: 'ayesha.khan@example.com',
  phoneNumber: testPhoneNumber,
  accountStatus: AccountStatus.active,
  language: language,
  safetyCheckTimeoutSeconds: safetyCheckTimeoutSeconds,
  routeDeviationMeters: 100,
  delayThresholdMinutes: 10,
  lowBatteryPercent: 15,
  platform: DevicePlatform.android,
  appVersion: '0.1.0+1',
  registeredAt: testTime,
  lastActiveAt: testTime,
);

TrustedContactsCompanion aContact({
  String id = 'contact-1',
  String ownerUserId = testUserId,
  String name = 'Sara',
  String phoneNumber = testPhoneNumber,
  ContactStatus status = ContactStatus.active,
  bool sosSharing = true,
  DateTime? invitedAt,
}) => TrustedContactsCompanion.insert(
  id: id,
  ownerUserId: ownerUserId,
  contactName: name,
  phoneNumber: phoneNumber,
  status: status,
  sosSharing: sosSharing,
  voiceAuthorized: false,
  invitedAt: invitedAt ?? testTime,
);

JourneysCompanion aJourney({String id = 'journey-1', DateTime? endedAt}) =>
    JourneysCompanion.insert(
      id: id,
      userId: testUserId,
      destinationName: 'Home',
      destinationLatitude: 33.6844,
      destinationLongitude: 73.0479,
      plannedRoute: 'encoded-route',
      expectedArrivalAt: testTime,
      startedAt: testTime,
      endedAt: Value(endedAt),
      status: endedAt == null ? JourneyStatus.active : JourneyStatus.ended,
    );

JourneyLocationsCompanion aJourneyLocation({
  required String id,
  String journeyId = 'journey-1',
}) => JourneyLocationsCompanion.insert(
  id: id,
  journeyId: journeyId,
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 12,
  recordedAt: testTime,
);

IncidentsCompanion anIncident({String id = 'incident-1'}) =>
    IncidentsCompanion.insert(
      id: id,
      userId: testUserId,
      trigger: IncidentTrigger.manual,
      startedAt: testTime,
      syncStatus: SyncStatus.pending,
    );

EvidenceCompanion someEvidence({String incidentId = 'incident-1'}) =>
    EvidenceCompanion.insert(
      id: 'evidence-1',
      incidentId: incidentId,
      type: EvidenceType.textDetail,
      detailText: const Value('A car followed me.'),
      recordedAt: testTime,
    );

IncidentSharesCompanion aShare({
  String incidentId = 'incident-1',
  String trustedContactId = 'contact-1',
}) => IncidentSharesCompanion.insert(
  incidentId: incidentId,
  trustedContactId: trustedContactId,
  sharedAt: testTime,
);

EmergencyAlertsCompanion anAlert({
  String id = 'alert-1',
  String incidentId = 'incident-1',
  String trustedContactId = 'contact-1',
  AlertChannel channel = AlertChannel.push,
  AlertStatus status = AlertStatus.pending,
}) => EmergencyAlertsCompanion.insert(
  id: id,
  incidentId: incidentId,
  trustedContactId: trustedContactId,
  channel: channel,
  status: status,
  createdAt: testTime,
);
