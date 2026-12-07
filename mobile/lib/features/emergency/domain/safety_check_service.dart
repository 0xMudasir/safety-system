import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/isolated_step.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';

/// Starts safety checks and closes them with the user's answer, or with none
/// (FR-5, FR-6, BR-1). Journey monitoring (M3) and risk detection (M2) start
/// them; a manual SOS never does. Used only while a user is signed in.
///
/// Each check is kept on the phone and queued for the backend (API-11) when
/// it starts and again when it closes, so it survives a restart and its
/// outcome is synced (BR-13). Saving, queueing and the notification can each
/// fail on their own; a failure is logged and the check goes on (BR-14).
final class SafetyCheckService {
  SafetyCheckService({
    required this._auth,
    required this._local,
    required this._sync,
    required this._notice,
    required this._emergencies,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final AuthService _auth;
  final LocalSafetyChecks _local;
  final SafetyCheckSync _sync;
  final SafetyCheckNotice _notice;
  final EmergencyService _emergencies;
  final IdGenerator _ids;
  final Clock _clock;
  final AppLogger _logger;

  /// The check waiting for an answer, kept on the phone, so it goes on after
  /// the app restarts (REL-2).
  Future<SafetyCheckPending?> current() async {
    final userId = _signedInUserId();
    final check = await _local.pending(userId);
    return check == null ? null : await _pending(userId, check);
  }

  /// Starts a safety check for [reason], with [journeyId] for a route
  /// deviation or delay (FR-19). The user has their response time to answer
  /// (BR-2).
  Future<SafetyCheckPending> start(
    RiskEventReason reason, {
    String? journeyId,
  }) async {
    final userId = _signedInUserId();
    final check = SafetyCheck(
      id: _ids.newId(),
      reason: reason,
      journeyId: journeyId,
      occurredAt: _clock.now().toUtc(),
    );
    final pending = await _pending(userId, check);
    await _keep(userId, check);
    await runIsolated(
      _logger,
      () => _notice.show(pending),
      'A safety check could not be shown as a notification',
    );
    _logger.info('Safety check started: ${reason.name}');
    return pending;
  }

  /// How long is left to answer [pending]; none once its time is up.
  Duration timeLeft(SafetyCheckPending pending) {
    final left = pending.deadline.difference(_clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// "I'm safe": the answer is recorded, and monitoring goes on (FR-5).
  Future<void> confirmSafe(SafetyCheck check) async {
    await _close(
      _signedInUserId(),
      check.closedAs(
        SafetyCheckOutcome.safe,
        respondedAt: _clock.now().toUtc(),
      ),
    );
    _logger.info('Safety check answered: safe');
  }

  /// "I need help": the emergency starts (FR-5, UC-07 2a).
  Future<EmergencyActive> requestHelp(SafetyCheck check) =>
      _escalate(check, SafetyCheckOutcome.help);

  /// No answer before the time ran out: the emergency starts (FR-6, UC-07
  /// 2b).
  Future<EmergencyActive> expire(SafetyCheck check) =>
      _escalate(check, SafetyCheckOutcome.noResponse);

  /// Starts the emergency first, so the alerts are not held up (PER-4), then
  /// links the check to it. The incident is queued before the check, so the
  /// backend has it when the check arrives.
  Future<EmergencyActive> _escalate(
    SafetyCheck check,
    SafetyCheckOutcome outcome,
  ) async {
    final userId = _signedInUserId();
    final answeredAt = _clock.now().toUtc();
    final active = await _emergencies.start(IncidentTrigger.safetyCheck);
    await _close(
      userId,
      check.closedAs(
        outcome,
        respondedAt: outcome == SafetyCheckOutcome.help ? answeredAt : null,
        incidentId: active.incident.id,
      ),
    );
    _logger.info('Safety check escalated: ${outcome.name}');
    return active;
  }

  Future<SafetyCheckPending> _pending(String userId, SafetyCheck check) async =>
      SafetyCheckPending(
        check: check,
        deadline: check.occurredAt.add(await _responseTime(userId)),
      );

  /// The user's own response time. The phone always has it once they are
  /// signed in; if it can't be read, the check still runs, with the default.
  Future<Duration> _responseTime(String userId) async {
    try {
      final time = await _local.responseTime(userId);
      if (time != null) {
        return time;
      }
      _logger.warn('No safety check response time on the phone');
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The safety check response time could not be read',
        error,
        stackTrace,
      );
    }
    return AppConstants.safetyCheckFallbackTime;
  }

  Future<void> _close(String userId, SafetyCheck closed) async {
    await _keep(userId, closed);
    await runIsolated(
      _logger,
      () => _notice.clear(closed),
      'The notification of a safety check could not be taken away',
    );
  }

  Future<void> _keep(String userId, SafetyCheck check) async {
    await runIsolated(
      _logger,
      () => _local.save(userId, check),
      'A safety check could not be saved',
    );
    await runIsolated(
      _logger,
      () => _sync.putRiskEvent(check),
      'A safety check could not be queued for the backend',
    );
  }

  String _signedInUserId() =>
      _auth.currentUser?.id ??
      (throw StateError('Safety checks run only while signed in.'));
}
