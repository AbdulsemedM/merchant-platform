import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A person's PIN on this device: a salted slow hash and the failure count.
/// The PIN never leaves the device and never signs anyone in on the server
/// (ADR 0004, slice 1 spec §4.5).
@immutable
class PinRecord {
  const PinRecord({
    required this.salt,
    required this.hash,
    required this.iterations,
    this.failures = 0,
    this.lockedUntil,
    this.biometric = false,
  });

  final String salt;
  final String hash;
  final int iterations;
  final int failures;
  final DateTime? lockedUntil;

  /// The person chose to unlock with a biometric too. It lives with the PIN,
  /// so it goes whenever the PIN does.
  final bool biometric;

  PinRecord withFailures(int failures, DateTime? lockedUntil) => PinRecord(
    salt: salt,
    hash: hash,
    iterations: iterations,
    failures: failures,
    lockedUntil: lockedUntil,
    biometric: biometric,
  );

  PinRecord withBiometric(bool on) => PinRecord(
    salt: salt,
    hash: hash,
    iterations: iterations,
    failures: failures,
    lockedUntil: lockedUntil,
    biometric: on,
  );

  Map<String, dynamic> toJson() => {
    'salt': salt,
    'hash': hash,
    'iterations': iterations,
    'failures': failures,
    'lockedUntil': lockedUntil?.toIso8601String(),
    'biometric': biometric,
  };

  factory PinRecord.fromJson(Map<String, dynamic> json) => PinRecord(
    salt: json['salt'] as String,
    hash: json['hash'] as String,
    iterations: json['iterations'] as int,
    failures: json['failures'] as int? ?? 0,
    lockedUntil: json['lockedUntil'] == null ? null : DateTime.parse(json['lockedUntil'] as String),
    biometric: json['biometric'] as bool? ?? false,
  );
}

sealed class PinCheck {
  const PinCheck();
}

class PinOk extends PinCheck {
  const PinOk();
}

class PinWrong extends PinCheck {
  const PinWrong(this.lockedUntil);

  /// Set when this failure started a pause.
  final DateTime? lockedUntil;
}

class PinLocked extends PinCheck {
  const PinLocked(this.until);

  final DateTime until;
}

/// Too many failures: the PIN is gone and the person must sign in again.
class PinDisabled extends PinCheck {
  const PinDisabled();
}

/// Pause after the n-th wrong PIN in a row: none for the first four, 30 s at
/// the fifth, doubling after that; the tenth disables the PIN.
Duration? pauseAfter(int failures) => failures < 5 ? null : Duration(seconds: 30 * (1 << (failures - 5)));

const maxPinFailures = 10;

bool isValidPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin);

/// Stores and checks PINs. Storage is abstract so tests can run in memory.
class PinVault {
  PinVault({PinStorage? storage, this.iterations, DateTime Function()? clock})
    : _storage = storage ?? SecurePinStorage(),
      _clock = clock ?? DateTime.now;

  /// PBKDF2-HMAC-SHA256 rounds for new PINs. When null (the app), each new
  /// PIN is calibrated on this phone to take about [targetCheckTime] to check;
  /// tests pass a small fixed number. Each record keeps its own count, so
  /// PINs made with another count still check.
  final int? iterations;
  final PinStorage _storage;
  final DateTime Function() _clock;

  /// Slow enough to make guessing from a copied record costly, quick enough
  /// not to annoy at every unlock (slice 1 spec §8).
  static const targetCheckTime = Duration(milliseconds: 300);

  /// Bounds for calibration. The floor is for phones without native PBKDF2
  /// (pure Dart, ~25 µs per round on a desktop CPU), where a check would
  /// otherwise take seconds; the ceiling keeps the hash tolerable if timing
  /// is misread.
  static const minIterations = 10000;
  static const maxIterations = 1000000;
  static const _probeIterations = 10000;

  Future<bool> hasPin(String userId) async => (await _storage.read(userId)) != null;

  Future<void> setPin(String userId, String pin) async {
    if (!isValidPin(pin)) throw ArgumentError('A PIN is 4 to 6 digits');
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final iterations = this.iterations ?? await calibrate();
    final hash = await _derive(pin, salt, iterations);
    // A changed PIN keeps the person's biometric choice.
    final biometric = (await _storage.read(userId))?.biometric ?? false;
    await _storage.write(
      userId,
      PinRecord(salt: base64Encode(salt), hash: base64Encode(hash), iterations: iterations, biometric: biometric),
    );
  }

  Future<PinCheck> check(String userId, String pin) async {
    final record = await _storage.read(userId);
    if (record == null) return const PinDisabled();
    final now = _clock();
    final until = record.lockedUntil;
    if (until != null && now.isBefore(until)) return PinLocked(until);

    final hash = await _derive(pin, base64Decode(record.salt), record.iterations);
    if (_equal(hash, base64Decode(record.hash))) {
      if (record.failures > 0) await _storage.write(userId, record.withFailures(0, null));
      return const PinOk();
    }

    final failures = record.failures + 1;
    if (failures >= maxPinFailures) {
      await _storage.remove(userId);
      return const PinDisabled();
    }
    final pause = pauseAfter(failures);
    final lockedUntil = pause == null ? null : now.add(pause);
    await _storage.write(userId, record.withFailures(failures, lockedUntil));
    return PinWrong(lockedUntil);
  }

  Future<void> remove(String userId) => _storage.remove(userId);

  Future<bool> biometricEnabled(String userId) async => (await _storage.read(userId))?.biometric ?? false;

  /// Turns biometric unlock on or off for [userId]; needs a PIN set first.
  Future<void> setBiometric(String userId, {required bool enabled}) async {
    final record = await _storage.read(userId);
    if (record == null) throw StateError('Set a PIN first');
    await _storage.write(userId, record.withBiometric(enabled));
  }

  /// After a matching biometric: it proved the person, like the right PIN,
  /// so the wrong-PIN count and any pause are cleared.
  Future<void> biometricPassed(String userId) async {
    final record = await _storage.read(userId);
    if (record != null && (record.failures > 0 || record.lockedUntil != null)) {
      await _storage.write(userId, record.withFailures(0, null));
    }
  }

  /// The rounds that take about [targetCheckTime] on this phone, from the
  /// faster of two short timed runs (the first may include warm-up), rounded
  /// down to thousands and kept within [minIterations]..[maxIterations].
  static Future<int> calibrate() async {
    final salt = List<int>.filled(16, 0);
    var fastest = const Duration(days: 1);
    for (var i = 0; i < 2; i++) {
      final watch = Stopwatch()..start();
      await _derive('000000', salt, _probeIterations);
      if (watch.elapsed < fastest) fastest = watch.elapsed;
    }
    return iterationsFor(fastest);
  }

  /// See [calibrate]; [probe] is the time [_probeIterations] rounds took.
  @visibleForTesting
  static int iterationsFor(Duration probe) {
    final micros = max(probe.inMicroseconds, 1);
    final ideal = _probeIterations * targetCheckTime.inMicroseconds ~/ micros;
    return (ideal ~/ 1000 * 1000).clamp(minIterations, maxIterations);
  }

  static Future<List<int>> _derive(String pin, List<int> salt, int iterations) async {
    final kdf = Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256);
    final key = await kdf.deriveKeyFromPassword(password: pin, nonce: salt);
    return key.extractBytes();
  }

  /// Constant-time comparison.
  static bool _equal(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

abstract class PinStorage {
  Future<PinRecord?> read(String userId);
  Future<void> write(String userId, PinRecord record);
  Future<void> remove(String userId);
}

class SecurePinStorage implements PinStorage {
  SecurePinStorage([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  String _key(String userId) => 'auth.pin.$userId';

  @override
  Future<PinRecord?> read(String userId) async {
    final raw = await _storage.read(key: _key(userId));
    return raw == null ? null : PinRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(String userId, PinRecord record) => _storage.write(key: _key(userId), value: jsonEncode(record.toJson()));

  @override
  Future<void> remove(String userId) => _storage.delete(key: _key(userId));
}

class InMemoryPinStorage implements PinStorage {
  final Map<String, PinRecord> records = {};

  @override
  Future<PinRecord?> read(String userId) async => records[userId];

  @override
  Future<void> write(String userId, PinRecord record) async => records[userId] = record;

  @override
  Future<void> remove(String userId) async => records.remove(userId);
}
