import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// Rows for database tests, with the fields a test doesn't care about filled in.
const testUserId = 'user-1';
const testPhoneNumber = '+923001234567';
final testTime = DateTime.utc(2026, 12, 5, 9, 30);

TrustedContactsCompanion aContact({
  String id = 'contact-1',
  String phoneNumber = testPhoneNumber,
  ContactStatus status = ContactStatus.active,
}) => TrustedContactsCompanion.insert(
  id: id,
  ownerUserId: testUserId,
  contactName: 'Sara',
  phoneNumber: phoneNumber,
  status: status,
  sosSharing: true,
  voiceAuthorized: false,
  invitedAt: testTime,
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
}) => EmergencyAlertsCompanion.insert(
  id: id,
  incidentId: incidentId,
  trustedContactId: trustedContactId,
  channel: AlertChannel.push,
  status: AlertStatus.pending,
  createdAt: testTime,
);
