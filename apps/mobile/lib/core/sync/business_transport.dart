import 'package:synclane/synclane.dart';

/// The payload key that names who made a change. It never reaches the server
/// in the body: [BusinessTransport] moves it to `X-Actor-Id`.
const actorKey = '_actor';

/// The payload key holding what a change replaced, so discarding it can put
/// the row back. Payload keys starting with `_` stay on the phone.
const beforeKey = '_before';

/// The payload key naming the product a price belongs to. Declared in the
/// prices entity's `references`, so a price waits for its product's create
/// (and fails with it); never sent.
const productKey = '_product';

/// The payload key listing the products of a sale's lines, so the sale waits
/// for those added offline. Declared in its `references`; never sent.
const productsKey = '_products';

/// Sends sync requests to the business they belong to (ADR 0001: account =
/// business). synclane's paths are the same for every business
/// (`/locations`, `/sync/locations/changes`); this puts each request under
/// `/businesses/<accountId>` and names the person who made the change in
/// `X-Actor-Id` (slice 2 spec §4.1).
class BusinessTransport implements SyncTransport {
  BusinessTransport(this._inner);

  final SyncTransport _inner;

  @override
  Future<SyncResponse> send(SyncRequest request) {
    var body = request.body;
    String? actor;
    if (body is Map<String, Object?> && body.keys.any((k) => k.startsWith('_'))) {
      actor = body[actorKey] as String?;
      body = {...body}..removeWhere((k, _) => k.startsWith('_'));
    }
    return _inner.send(
      request.copyWith(
        path: '/businesses/${Uri.encodeComponent(request.accountId)}${request.path}',
        body: body,
        headers: {...request.headers, 'X-Actor-Id': ?actor},
      ),
    );
  }

  @override
  Future<void> close() => _inner.close();
}
