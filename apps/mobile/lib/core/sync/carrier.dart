import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../db/identity_cache.dart';

/// Chooses whose token carries a business's sync requests (slice 2 spec
/// §4.1): the person using the app if they belong to the business, else
/// anyone else signed in on the phone who does. The actor of each change is
/// named separately, so the carrier can be someone else.
class SyncCarrier {
  SyncCarrier({required ApiClient api, required IdentityCache cache, required String? Function() activeUserId})
    : _api = api,
      _cache = cache,
      _activeUserId = activeUserId;

  final ApiClient _api;
  final IdentityCache _cache;
  final String? Function() _activeUserId;

  /// The carrier last chosen for each business, to refresh the right person.
  final Map<String, String> _chosen = {};

  /// The person carrying [businessId]'s requests now, if anyone can.
  Future<String?> carrierFor(String businessId) async {
    final members = await _cache.peopleIn(businessId);
    final active = _activeUserId();
    final ordered = [if (active != null && members.contains(active)) active, ...members.where((m) => m != active)];
    for (final userId in ordered) {
      if (_api.sessionFor(userId) != null) {
        _chosen[businessId] = userId;
        return userId;
      }
    }
    _chosen.remove(businessId);
    return null;
  }

  /// For `SyncAuthentication.accessToken`. Null: nobody in the business is signed in here.
  Future<String?> accessToken(String businessId) async {
    final userId = await carrierFor(businessId);
    return userId == null ? null : _api.sessionFor(userId)?.tokens.accessToken;
  }

  /// For `SyncAuthentication.refresh`, after a 401. Refreshes the carrier
  /// through the same refresh the app uses, so two refreshes never race. If
  /// the carrier's session ended, someone else may carry the requests.
  Future<bool> refresh(String businessId) async {
    final userId = _chosen[businessId] ?? await carrierFor(businessId);
    if (userId == null) return false;
    try {
      final refreshed = await _api.refreshSession(userId);
      if (refreshed != null) return true;
    } on DioException {
      return false;
    }
    return await carrierFor(businessId) != null;
  }
}
