// PIN hash benchmark: PBKDF2-HMAC-SHA256 against Argon2id, both from the
// `cryptography` package the app already uses (slice 1 spec §8, open item 4).
//
// Plain Dart, no Flutter, so it runs both inside the app on a phone
// (pin_hash_benchmark.dart) and on a computer:
//   dart compile exe benchmark/pin_hash_core.dart -o build/pin_hash && build/pin_hash
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// One configuration to time.
sealed class Candidate {
  const Candidate();

  String get label;
  KdfAlgorithm build();
}

class Pbkdf2Candidate extends Candidate {
  const Pbkdf2Candidate(this.iterations);

  final int iterations;

  @override
  String get label => 'PBKDF2-SHA256  ${iterations ~/ 1000}k iterations';

  @override
  KdfAlgorithm build() => Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: iterations, bits: 256);
}

class Argon2Candidate extends Candidate {
  const Argon2Candidate({required this.memoryKiB, required this.iterations, this.parallelism = 1});

  final int memoryKiB;
  final int iterations;
  final int parallelism;

  @override
  String get label => 'Argon2id       ${memoryKiB ~/ 1024} MiB, t=$iterations, p=$parallelism';

  @override
  KdfAlgorithm build() =>
      Argon2id(memory: memoryKiB, iterations: iterations, parallelism: parallelism, hashLength: 32);
}

/// What the app ships today, the OWASP 2023 minimums, and steps around them.
const defaultCandidates = <Candidate>[
  Pbkdf2Candidate(50000),
  Pbkdf2Candidate(120000), // current PinVault default
  Pbkdf2Candidate(210000),
  Pbkdf2Candidate(600000), // OWASP minimum for PBKDF2-SHA256
  Argon2Candidate(memoryKiB: 8 * 1024, iterations: 1),
  Argon2Candidate(memoryKiB: 12 * 1024, iterations: 3), // OWASP alternative
  Argon2Candidate(memoryKiB: 19 * 1024, iterations: 2), // OWASP minimum for Argon2id
  Argon2Candidate(memoryKiB: 46 * 1024, iterations: 1), // OWASP alternative
];

class Result {
  Result(this.candidate, this.implementation, this.millis, this.isolateMillis);

  final Candidate candidate;

  /// The class that did the work, e.g. FlutterPbkdf2 (native) or DartPbkdf2.
  final String implementation;

  /// Each run on the calling isolate, in ms.
  final List<int> millis;

  /// One run in a fresh isolate (`Isolate.run`), spawn cost included. Null when
  /// skipped or when the implementation needs the platform (plugins can't run there).
  final int? isolateMillis;

  int get median => (List.of(millis)..sort())[millis.length ~/ 2];
  int get worst => millis.reduce(max);

  String row() =>
      '${candidate.label.padRight(40)} ${implementation.padRight(16)} median ${'$median'.padLeft(5)} ms   worst ${'$worst'.padLeft(5)} ms'
      '${isolateMillis == null ? '' : '   in isolate ${'$isolateMillis'.padLeft(5)} ms'}';
}

/// Times one hash of a 6-digit PIN with a 16-byte salt, as PinVault does.
Future<int> timeOnce(Candidate c) async {
  final salt = List<int>.generate(16, (i) => i * 7);
  final watch = Stopwatch()..start();
  final key = await c.build().deriveKeyFromPassword(password: '482913', nonce: salt);
  await key.extractBytes();
  return watch.elapsedMilliseconds;
}

/// Runs every candidate [runs] times after one warm-up, and once in an isolate.
/// Reports each line through [log] as it finishes.
Future<List<Result>> runBenchmark({
  List<Candidate> candidates = defaultCandidates,
  int runs = 5,
  bool inIsolate = true,
  void Function(String line) log = print,
  Future<int> Function()? calibrate,
}) async {
  log('PIN hash benchmark — ${Platform.operatingSystem} ${Platform.operatingSystemVersion}, '
      '${Platform.numberOfProcessors} cores');
  log('Each row: $runs runs after a warm-up. Target: about 300 ms per check (slice 1 spec §8).');
  final results = <Result>[];
  for (final c in candidates) {
    await timeOnce(c); // warm-up
    final millis = [for (var i = 0; i < runs; i++) await timeOnce(c)];
    int? isolate;
    if (inIsolate) {
      try {
        isolate = await Isolate.run(() => timeOnce(c));
      } on Object {
        isolate = null;
      }
    }
    final result = Result(c, c.build().runtimeType.toString(), millis, isolate);
    results.add(result);
    log(result.row());
  }
  log('');
  for (final line in suggestions(results)) {
    log(line);
  }
  if (calibrate != null) {
    final chosen = await calibrate();
    final check = await timeOnce(Pbkdf2Candidate(chosen));
    log('  PinVault would choose ${chosen ~/ 1000}k iterations here; one check then took $check ms');
  }
  return results;
}

/// Settings that would land near [targetMs], scaled linearly from the
/// measurements (both algorithms' cost grows linearly with iterations).
List<String> suggestions(List<Result> results, {int targetMs = 300}) {
  final lines = <String>['Settings near $targetMs ms on this device (linear estimate):'];
  final pbkdf2 = results.where((r) => r.candidate is Pbkdf2Candidate && r.median > 0).toList();
  if (pbkdf2.isNotEmpty) {
    final r = pbkdf2.last;
    final perIteration = r.median / (r.candidate as Pbkdf2Candidate).iterations;
    final iterations = (targetMs / perIteration / 10000).floor() * 10000;
    lines.add('  PBKDF2-SHA256: about ${iterations ~/ 1000}k iterations');
  }
  for (final memoryMiB in [19, 46]) {
    final argon = results
        .where((r) => r.candidate is Argon2Candidate && (r.candidate as Argon2Candidate).memoryKiB == memoryMiB * 1024)
        .toList();
    if (argon.isEmpty || argon.last.median == 0) continue;
    final c = argon.last.candidate as Argon2Candidate;
    final perPass = argon.last.median / c.iterations;
    final passes = (targetMs / perPass).floor();
    lines.add(
      passes >= 1
          ? '  Argon2id $memoryMiB MiB: t=$passes (${(perPass * passes).round()} ms)'
          : '  Argon2id $memoryMiB MiB: one pass already takes ${perPass.round()} ms, over the target',
    );
  }
  return lines;
}

Future<void> main() async => runBenchmark();
