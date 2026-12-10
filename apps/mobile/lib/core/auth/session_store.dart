import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/models.dart';

/// A person signed in on this device.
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

/// The sessions of everyone signed in on this device (a shared shop phone has
/// several, ADR 0004). Tokens never go to SharedPreferences.
abstract class SessionStore {
  Future<List<Session>> readAll();

  /// Adds or replaces the session for `session.user.id`.
  Future<void> write(Session session);

  Future<void> remove(String userId);
}

/// Android Keystore-backed storage.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'auth.sessions';
  final FlutterSecureStorage _storage;

  Future<Map<String, dynamic>> _read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on Object {
      await _storage.delete(key: _key); // unreadable after an app update: everyone signs in again
      return {};
    }
  }

  @override
  Future<List<Session>> readAll() async =>
      [for (final v in (await _read()).values) Session.fromJson(v as Map<String, dynamic>)];

  @override
  Future<void> write(Session session) async {
    final all = await _read();
    all[session.user.id] = session.toJson();
    await _storage.write(key: _key, value: jsonEncode(all));
  }

  @override
  Future<void> remove(String userId) async {
    final all = await _read()..remove(userId);
    await _storage.write(key: _key, value: jsonEncode(all));
  }
}

/// For tests.
class InMemorySessionStore implements SessionStore {
  InMemorySessionStore([Iterable<Session> sessions = const []]) : sessions = {for (final s in sessions) s.user.id: s};

  final Map<String, Session> sessions;

  @override
  Future<List<Session>> readAll() async => sessions.values.toList();

  @override
  Future<void> write(Session session) async => sessions[session.user.id] = session;

  @override
  Future<void> remove(String userId) async => sessions.remove(userId);
}
