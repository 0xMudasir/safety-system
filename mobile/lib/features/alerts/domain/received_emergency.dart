import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/location_source.dart';

/// An emergency of someone who selected this user for SOS sharing, as the
/// backend shows it to them (API-21, FR-24, BR-7). Times are in UTC.
final class ReceivedEmergency {
  const ReceivedEmergency({
    required this.incidentId,
    required this.userName,
    required this.startedAt,
    this.latestLocation,
  });

  final String incidentId;

  /// The name of the person whose emergency it is.
  final String userName;
  final DateTime startedAt;

  /// Null until their phone has shared a location.
  final LocationFix? latestLocation;

  @override
  bool operator ==(Object other) =>
      other is ReceivedEmergency &&
      other.incidentId == incidentId &&
      other.userName == userName &&
      other.startedAt == startedAt &&
      other.latestLocation == latestLocation;

  @override
  int get hashCode =>
      Object.hash(incidentId, userName, startedAt, latestLocation);
}

/// The emergencies going on now that this user was selected for (API-21).
abstract interface class ReceivedEmergencies {
  /// Throws an [ApiFailure] when the backend can't be reached or refuses,
  /// and a [FormatException] for an answer it doesn't understand.
  Future<List<ReceivedEmergency>> list();
}

/// What SCR-20 shows of one emergency.
sealed class ReceivedEmergencyView {
  const ReceivedEmergencyView();
}

/// Before the backend has answered.
final class ReceivedEmergencyLoading extends ReceivedEmergencyView {
  const ReceivedEmergencyLoading();
}

/// The emergency is going on. [current] is false when the last refresh
/// failed, so what is shown may be out of date.
final class ReceivedEmergencyOngoing extends ReceivedEmergencyView {
  const ReceivedEmergencyOngoing(this.emergency, {this.current = true});

  final ReceivedEmergency emergency;
  final bool current;

  @override
  bool operator ==(Object other) =>
      other is ReceivedEmergencyOngoing &&
      other.emergency == emergency &&
      other.current == current;

  @override
  int get hashCode => Object.hash(emergency, current);
}

/// The backend no longer shows it: the person ended it, or no longer shares
/// it with this user (BR-7).
final class ReceivedEmergencyOver extends ReceivedEmergencyView {
  const ReceivedEmergencyOver();
}

/// The backend couldn't be reached before it had answered once.
final class ReceivedEmergencyUnreachable extends ReceivedEmergencyView {
  const ReceivedEmergencyUnreachable();
}

/// Reads one received emergency again for SCR-20 (FR-24).
final class ReceivedEmergencyReader {
  const ReceivedEmergencyReader({
    required this._emergencies,
    required this._logger,
  });

  final ReceivedEmergencies _emergencies;
  final AppLogger _logger;

  /// What SCR-20 shows of [incidentId] after asking the backend again. When
  /// the backend can't answer, what [shown] already holds stays, marked out
  /// of date.
  Future<ReceivedEmergencyView> refresh(
    String incidentId, {
    required ReceivedEmergencyView shown,
  }) async {
    try {
      for (final emergency in await _emergencies.list()) {
        if (emergency.incidentId == incidentId) {
          return ReceivedEmergencyOngoing(emergency);
        }
      }
      return const ReceivedEmergencyOver();
    } on ApiUnreachable {
      return _keep(shown);
    } on Exception catch (error, stackTrace) {
      _logger.error('The emergency could not be refreshed', error, stackTrace);
      return _keep(shown);
    }
  }

  ReceivedEmergencyView _keep(ReceivedEmergencyView shown) => switch (shown) {
    ReceivedEmergencyLoading() => const ReceivedEmergencyUnreachable(),
    ReceivedEmergencyOngoing(:final emergency) => ReceivedEmergencyOngoing(
      emergency,
      current: false,
    ),
    ReceivedEmergencyOver() || ReceivedEmergencyUnreachable() => shown,
  };
}
