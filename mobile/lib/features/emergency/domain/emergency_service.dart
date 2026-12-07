import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Starts emergencies and keeps them on the phone (FR-1, FR-36, FR-37). Used
/// only while a user is signed in.
///
/// Starting does only what must happen before the user is in the emergency:
/// the incident is saved on the phone and queued for the backend. The alerts
/// and the starting location follow in [followUp], so neither can delay the
/// emergency (PER-1) or end it (BR-14).
final class EmergencyService {
  EmergencyService({
    required this._auth,
    required this._local,
    required this._sync,
    required this._communicator,
    required this._location,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final AuthService _auth;
  final LocalIncidents _local;
  final IncidentSync _sync;
  final EmergencyCommunicator _communicator;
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
    return EmergencyActive(incident: incident, savedOnPhone: savedOnPhone);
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
      _isolated(
        () => _recordStartLocation(incident),
        'The starting location of an emergency could not be kept',
      ),
    ]);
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

  /// Where the user is when the emergency starts, or that the phone can't
  /// tell (FR-36).
  Future<void> _recordStartLocation(Incident incident) async {
    // TODO(C5): keep recording the location while the emergency is active.
    final fix = await _location.current(
      timeLimit: AppConstants.startLocationTimeLimit,
    );
    final evidence = LocationEvidence(
      id: _ids.newId(),
      incidentId: incident.id,
      fix: fix,
      recordedAt: fix?.recordedAt ?? _clock.now().toUtc(),
    );
    await _local.saveLocation(evidence);
    await _sync.putLocation(evidence);
  }

  Future<void> _isolated(Future<void> Function() step, String failure) async {
    try {
      await step();
    } on Exception catch (error, stackTrace) {
      _logger.error(failure, error, stackTrace);
    }
  }

  String _signedInUserId() =>
      _auth.currentUser?.id ??
      (throw StateError('Emergencies are kept only while signed in.'));
}
