import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/models.dart';

/// A signed-in person on this device.
@immutable
class Session {
  const Session({required this.tokens, required this.user});

  final Tokens tokens;
  final UserProfile user;

  Session copyWith({Tokens? tokens, UserProfile? user}) => Session(tokens: tokens ?? this.tokens, user: user ?? this.user);

  Map<String, dynamic> toJson() => {
    'accessToken': tokens.accessToken,
    'refreshToken': tokens.refreshToken,
    'user': user.toJson(),
  };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    tokens: Tokens(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String),
    user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
  );
}

/// Keeps the session across restarts. Tokens never go to SharedPreferences.
abstract class SessionStore {
  Future<Session?> read();
  Future<void> write(Session session);
  Future<void> clear();
}

/// Android Keystore-backed storage (ADR 0004).
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'auth.session';
  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      await clear(); // unreadable after an app update: sign in again
      return null;
    }
  }

  @override
  Future<void> write(Session session) => _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// For tests.
class InMemorySessionStore implements SessionStore {
  InMemorySessionStore([this.session]);

  Session? session;

  @override
  Future<Session?> read() async => session;

  @override
  Future<void> write(Session session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}
