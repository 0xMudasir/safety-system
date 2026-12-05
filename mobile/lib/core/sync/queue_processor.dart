import 'dart:convert';

import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/time/clock.dart';

/// What a send means for the queued operation.
enum SendOutcome {
  /// The backend has the change.
  done,

  /// The backend can't be reached, or can't take it now: try again later.
  retryLater,

  /// The backend refused it; trying again now would not help.
  refused,
}

/// Sends the queued operations to the backend (FR-45, FR-48).
final class QueueProcessor {
  QueueProcessor({
    required this._store,
    required this._apiClient,
    required this._clock,
    required this._logger,
  });

  final QueuedOperationStore _store;
  final ApiClient _apiClient;
  final Clock _clock;
  final AppLogger _logger;

  /// Sends the due operations one at a time, emergency first and then in the
  /// order they were queued. It stops when the queue is empty or when the next
  /// operation must still wait. An operation that could not reach the backend
  /// waits where it is, so nothing after it is sent and the order is kept. A
  /// refused operation is set aside and the rest go on (DECISIONS D-025).
  Future<void> processDue() async {
    while (true) {
      final operation = await _store.next();
      if (operation == null || operation.nextAttemptAt.isAfter(_clock.now())) {
        return;
      }
      await _store.markSending(operation);
      switch (await _send(operation)) {
        case SendOutcome.done:
          await _store.complete(operation);
        case SendOutcome.refused:
          await _store.setAside(operation);
        case SendOutcome.retryLater:
          await _store.retryLater(operation, _clock.now());
      }
    }
  }

  Future<SendOutcome> _send(QueuedOperationRow operation) async {
    final ApiRequest request;
    try {
      request = ApiRequest.fromJson(jsonDecode(operation.payload));
    } on FormatException {
      _logger.warn(
        'Queued ${operation.type.name} operation ${operation.id} is '
        'unreadable; set aside.',
      );
      return SendOutcome.refused;
    }
    try {
      await _apiClient.send(request);
      return SendOutcome.done;
    } on ApiFailure catch (failure) {
      final outcome = sendOutcomeOf(request, failure);
      if (outcome == SendOutcome.refused) {
        _logger.warn(
          'Queued ${operation.type.name} operation ${operation.id} was '
          'refused ($failure); set aside.',
        );
      }
      return outcome;
    }
  }
}

/// What [failure] means for a queued [request]:
/// - no connection, a timeout, a server error or an expired sign-in: try
///   again later;
/// - a `DELETE` of something already gone (404): done (DECISIONS D-016);
/// - any other refusal (400, 403, 404, 409): set aside.
SendOutcome sendOutcomeOf(ApiRequest request, ApiFailure failure) =>
    switch (failure) {
      ApiUnreachable() => SendOutcome.retryLater,
      ApiError(
        code: ApiErrorCode.unauthenticated || ApiErrorCode.internalError,
      ) =>
        SendOutcome.retryLater,
      ApiError(code: ApiErrorCode.notFound)
          when request.method == HttpMethod.delete =>
        SendOutcome.done,
      ApiError() => SendOutcome.refused,
    };
