import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/logging/run_isolated.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';

/// Starts and ends emergencies and keeps them on the phone (FR-1, FR-36,
/// FR-37). Used only while a user is signed in.
///
/// Starting does only what must happen before the user is in the emergency:
/// the incident is saved on the phone and queued for the backend. The alerts
/// and the starting location follow in [followUp], so neither can delay the
/// emergency (PER-1) or end it (BR-14); the location is then recorded with
/// [recordLocation] every 15 s while it goes on (A5.7). Ending works the same
/// way: the end is saved and queued in [end], and the alerts stop and the
/// contacts are told in [followUpEnd].
final class EmergencyService {
  EmergencyService({
    required this._auth,
    required this._local,
    required this._sync,
    required this._communicator,
    required this._safeNotice,
    required this._location,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final AuthService _auth;
  final LocalIncidents _local;
  final IncidentSync _sync;
  final EmergencyCommunicator _communicator;
  final SafeNotice _safeNotice;
  final LocationSource _location;
  final IdGenerator _ids;
  final Clock _clock;
  final AppLogger _logger;

  /// The emergency kept on the phone, so one that was going on goes on after
  /// the app restarts (REL-2).
  Future<EmergencyState> current() async {
    final incident = await _local.active(_signedInUserId());
    return incident == null
        ? const NoEmergency()
        : EmergencyActive(incident: incident);
  }

  /// Starts an emergency, straight away, with no safety check first (BR-1).
  /// One started by the discreet SOS is quiet: nothing shows it yet (FR-3).
  /// While one is going on, that one is returned and no other starts.
  Future<EmergencyActive> start(IncidentTrigger trigger) async {
    final userId = _signedInUserId();
    final active = await _local.active(userId);
    if (active != null) {
      return EmergencyActive(incident: active);
    }
    final incident = Incident(
      id: _ids.newId(),
      trigger: trigger,
      startedAt: _clock.now().toUtc(),
    );
    final savedOnPhone = await _keep(userId, incident);
    _logger.info('Emergency started: ${trigger.name}');
    return EmergencyActive(
      incident: incident,
      savedOnPhone: savedOnPhone,
      quiet: trigger == IncidentTrigger.discreet,
    );
  }

  /// What follows a start, at the same time: the incident goes to the alerts
  /// (M4), and the user's location is recorded (FR-36). A failure in either
  /// is logged and leaves the emergency as it is (BR-14).
  Future<void> followUp(Incident incident) async {
    await Future.wait([
      _isolated(
        () => _communicator.emergencyStarted(incident),
        'The alerts could not be started for an emergency',
      ),
      recordLocation(incident),
    ]);
  }

  /// One reading of the user's location while [incident] goes on, kept on
  /// the phone and queued for the backend, where the contacts see the newest
  /// one (FR-24, FR-36): the phone's location now. When the phone can't give
  /// one in time, the last location it found, if newer than any kept, with
  /// the time it was taken (UC-08 E1); and the location is recorded as
  /// unavailable, once until one is found again (UC-11 E1). Nothing is kept
  /// or sent once the emergency has ended (SEC-6, PRV-3). A failure is
  /// logged, and the emergency goes on (BR-14).
  Future<void> recordLocation(Incident incident) => _isolated(
    () => _recordLocation(incident),
    'The location of an emergency could not be kept',
  );

  /// What SCR-13 shows about the emergency [incidentId], again each time it
  /// changes (USE-2, FR-27). A read that fails is logged, and the screen
  /// keeps what it last showed.
  Stream<EmergencyOverview> watchOverview(String incidentId) => _local
      .watchOverview(_signedInUserId(), incidentId)
      .handleError(
        (Object error, StackTrace stackTrace) => _logger.error(
          'The emergency overview could not be read',
          error,
          stackTrace,
        ),
      );

  /// Ends [incident] when the user confirms "I'm safe" (FR-1, UC-02 7b): the
  /// end time is recorded on the phone and the ended incident is queued for
  /// the backend (API-12), which then tells the contacts by push. An
  /// incident that has already ended is returned as it is: the end time is
  /// set once. A failure in either step is logged, and the emergency still
  /// ends.
  Future<Incident> end(Incident incident) async {
    if (incident.endedAt != null) {
      return incident;
    }
    final endedAt = _clock.now().toUtc();
    final ended = Incident(
      id: incident.id,
      trigger: incident.trigger,
      startedAt: incident.startedAt,
      endedAt: endedAt,
    );
    await _isolated(
      () => _local.end(incident.id, endedAt),
      'The end of an emergency could not be saved',
    );
    await _isolated(
      () => _sync.putIncident(ended),
      'The end of an emergency could not be queued for the backend',
    );
    _logger.info('Emergency ended');
    return ended;
  }

  /// What follows the end of [incident]: the alerts stop (M4, FR-25), then
  /// the contacts selected for SOS sharing are told that the user is safe,
  /// by SMS when the phone is offline (FR-1, BR-5), so no alert reaches them
  /// after that. A failure in either is logged.
  Future<void> followUpEnd(Incident incident) async {
    await _isolated(
      () => _communicator.emergencyEnded(incident),
      'The alerts could not be stopped for an ended emergency',
    );
    await _isolated(
      () => _safeNotice.send(_signedInUserId()),
      'The contacts could not be told that the user is safe',
    );
  }

  /// Saves [incident] on the phone and queues it for the backend. Returns
  /// false when the phone couldn't save it; the emergency goes on (FR-37).
  Future<bool> _keep(String userId, Incident incident) async {
    try {
      await _local.save(userId, incident);
    } on Exception catch (error, stackTrace) {
      _logger.error('An emergency could not be saved', error, stackTrace);
      return false;
    }
    await _isolated(
      () => _sync.putIncident(incident),
      'An emergency could not be queued for the backend',
    );
    return true;
  }

  Future<void> _recordLocation(Incident incident) async {
    final fix = await _location.current(
      timeLimit: AppConstants.emergencyLocationTimeLimit,
    );
    if (fix != null) {
      await _keepLocation(incident, fix, fix.recordedAt);
      return;
    }
    final known = await _location.lastKnown();
    final kept = await _local.latestKnownLocation(incident.id);
    if (known != null &&
        (kept == null || known.recordedAt.isAfter(kept.recordedAt)) &&
        !await _keepLocation(incident, known, known.recordedAt)) {
      return;
    }
    final latest = await _local.latestLocation(incident.id);
    if (latest == null || latest.isAvailable) {
      await _keepLocation(incident, null, _clock.now().toUtc());
    }
  }

  /// Keeps [fix], or that the location is unavailable when null, and queues
  /// it. Returns false when the emergency has ended, and nothing is kept.
  Future<bool> _keepLocation(
    Incident incident,
    LocationFix? fix,
    DateTime recordedAt,
  ) async {
    final evidence = LocationEvidence(
      id: _ids.newId(),
      incidentId: incident.id,
      fix: fix,
      recordedAt: recordedAt,
    );
    if (!await _local.saveLocation(evidence)) {
      return false;
    }
    await _sync.putLocation(evidence);
    return true;
  }

  Future<void> _isolated(Future<void> Function() step, String failure) =>
      runIsolated(_logger, step, failure);

  String _signedInUserId() =>
      _auth.currentUser?.id ??
      (throw StateError('Emergencies are kept only while signed in.'));
}
