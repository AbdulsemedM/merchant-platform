import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// This install's id (UUIDv7), created once and sent at every sign-in so the
/// server can register the device (ADR 0004). Not a secret.
String deviceId(SharedPreferences prefs) {
  const key = 'device.id';
  final existing = prefs.getString(key);
  if (existing != null) return existing;
  final id = const Uuid().v7();
  prefs.setString(key, id);
  return id;
}
