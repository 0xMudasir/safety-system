import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';

/// [ReceivedEmergencies] over the REST API: `GET /emergencies` (API-21),
/// straight to the backend, as SCR-20 shows its answer.
final class EmergenciesApi implements ReceivedEmergencies {
  const EmergenciesApi(this._client);

  final ApiClient _client;

  @override
  Future<List<ReceivedEmergency>> list() async {
    final answer = await _client.send(
      const ApiRequest.get(ApiPath.emergencies),
    );
    if (answer is! List<Object?>) {
      throw const FormatException('Not an API-21 answer.');
    }
    return [for (final entry in answer) _emergencyOf(entry)];
  }
}

ReceivedEmergency _emergencyOf(Object? json) {
  if (json case {
    _Field.incidentId: final String incidentId,
    _Field.userName: final String userName,
    _Field.startedAt: final String startedAt,
    _Field.latestLocation: final Object? latestLocation,
  }) {
    return ReceivedEmergency(
      incidentId: incidentId,
      userName: userName,
      startedAt: DateTime.parse(startedAt),
      latestLocation: latestLocation == null
          ? null
          : _locationOf(latestLocation),
    );
  }
  throw const FormatException('Not an API-21 emergency.');
}

LocationFix _locationOf(Object json) {
  if (json case {
    _Field.latitude: final num latitude,
    _Field.longitude: final num longitude,
    _Field.accuracyMeters: final num accuracyMeters,
    _Field.recordedAt: final String recordedAt,
  }) {
    return LocationFix(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      accuracyMeters: accuracyMeters.toDouble(),
      recordedAt: DateTime.parse(recordedAt),
    );
  }
  throw const FormatException('Not an API-21 location.');
}

/// The JSON fields of API-21.
abstract final class _Field {
  static const incidentId = 'incidentId';
  static const userName = 'userName';
  static const startedAt = 'startedAt';
  static const latestLocation = 'latestLocation';
  static const latitude = 'latitude';
  static const longitude = 'longitude';
  static const accuracyMeters = 'accuracyMeters';
  static const recordedAt = 'recordedAt';
}
