import 'package:synclane/synclane.dart';

/// synclane's HTTP classifier, keeping the API's error code (`{ code,
/// message, details }`, slice 1 spec §7) in the stored error, so the sync
/// screen can say why a change failed in the person's language. Only the
/// code is kept: never the message or details, which can hold personal data.
class ApiResponseClassifier extends HttpResponseClassifier {
  const ApiResponseClassifier();

  @override
  DeliveryOutcome classifyResponse(SyncResponse response, {required String operationId, required DateTime now}) {
    final outcome = super.classifyResponse(response, operationId: operationId, now: now);
    final code = switch (response.body) {
      {'code': final String code} when RegExp(r'^[a-z_]{1,64}$').hasMatch(code) => code,
      _ => null,
    };
    if (code == null) return outcome;
    SyncError withCode(SyncError e) => SyncError(
      category: e.category,
      message: 'HTTP ${response.statusCode}: $code',
      isRetryable: e.isRetryable,
      occurredAt: e.occurredAt,
      httpStatus: e.httpStatus,
      serverRequestId: e.serverRequestId,
      operationId: e.operationId,
    );
    return switch (outcome) {
      // A refusal answered with 409, not a version to merge with: the
      // person sees it failed, with its reason, and discards it.
      DeliveryConflicted(:final error) when refusalCodes.contains(code) => DeliveryRejected(withCode(error)),
      DeliveryRejected(:final error) => DeliveryRejected(withCode(error)),
      DeliveryConflicted(:final error, :final response) => DeliveryConflicted(withCode(error), response),
      DeliveryRetryable(:final error, :final retryAfter) => DeliveryRetryable(withCode(error), retryAfter: retryAfter),
      DeliveryUnauthenticated(:final error) => DeliveryUnauthenticated(withCode(error)),
      DeliverySucceeded() => outcome,
    };
  }
}

/// `409` codes that refuse a command rather than report a newer version
/// (slice 4 §4.6: one opening stock per product and location).
const refusalCodes = {'opening_exists'};

/// The API's error code in an error stored by [ApiResponseClassifier]
/// (`HTTP 403: permission_denied`), or null.
String? apiErrorCode(SyncError? error) =>
    error == null ? null : RegExp(r'^HTTP \d{3}: ([a-z_]+)$').firstMatch(error.message)?.group(1);
