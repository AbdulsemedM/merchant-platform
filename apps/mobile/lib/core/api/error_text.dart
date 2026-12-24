import '../../l10n/app_localizations.dart';
import '../catalog/catalog.dart' show maxActivePriceLevels;
import '../sync/entities.dart';
import 'api_error.dart';

/// Why a queued [entity] was refused. The API uses `opening_exists` for
/// stock and for what a customer already owed.
String refusalText(Object error, String entity, AppLocalizations l10n) =>
    error is ApiException && error.code == 'opening_exists' && entity == SyncedEntity.customerEntries
    ? l10n.customerOpeningExists
    : errorText(error, l10n);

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
    'invalid_credentials' => l10n.errorInvalidCredentials,
    'password_too_short' => l10n.errorPasswordTooShort,
    'password_too_long' => l10n.errorPasswordTooLong,
    'password_too_common' => l10n.errorPasswordTooCommon,
    'password_token_invalid' => l10n.errorPasswordTokenInvalid,
    'location_code_taken' => switch (error.details['suggestion']) {
      final String suggestion when suggestion.isNotEmpty => l10n.locationCodeTaken(suggestion),
      _ => l10n.locationCodeInUse,
    },
    'product_code_taken' => l10n.productCodeInUse,
    'unit_rules' => l10n.errorUnitRules,
    'last_price_level' => l10n.errorLastPriceLevel,
    'price_level_limit' => l10n.priceLevelLimit(maxActivePriceLevels),
    'version_conflict' => l10n.errorVersionConflict,
    'permission_denied' => l10n.errorPermissionDenied,
    'access_removed' => l10n.errorAccessRemoved,
    'actor_not_on_device' => l10n.errorActorNotOnDevice,
    'last_owner' => l10n.errorLastOwner,
    'member_exists' => l10n.errorMemberExists,
    'not_accepted' => l10n.errorNotAccepted,
    'opening_exists' => l10n.stockOpeningExists,
    'already_cancelled' => l10n.paymentCancelAlready,
    'quantity_precision' => l10n.stockQuantityPrecision,
    'product_archived' => l10n.stockProductArchived,
    _ => l10n.errorGeneric,
  };
}
