import '../../l10n/app_localizations.dart';
import 'api_error.dart';

/// A message for the person, in their language, for a failed API call
/// (slice 1 spec §9).
String errorText(Object error, AppLocalizations l10n) {
  if (error is NetworkException) return l10n.errorNoConnection;
  if (error is! ApiException) return l10n.errorGeneric;
  return switch (error.code) {
    'code_invalid' => l10n.errorCodeInvalid((error.details['attemptsLeft'] as int?) ?? 0),
    'code_expired' => l10n.errorCodeExpired,
    'too_many_requests' => l10n.errorTooManyRequests(error.retryAfter ?? 60),
    'invalid_identifier' => l10n.errorInvalidIdentifier,
    'invalid_phone' => l10n.errorInvalidPhone,
    'phone_taken' => l10n.errorPhoneTaken,
    'phone_required' => l10n.errorPhoneRequired,
    _ => l10n.errorGeneric,
  };
}
