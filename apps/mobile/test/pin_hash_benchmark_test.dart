import 'package:flutter_test/flutter_test.dart';

import '../benchmark/pin_hash_core.dart';

/// The benchmark itself runs on a phone; this only checks it still works.
void main() {
  test('the PIN hash benchmark runs and suggests settings', () async {
    final lines = <String>[];
    final results = await runBenchmark(
      candidates: const [Pbkdf2Candidate(1000), Argon2Candidate(memoryKiB: 19 * 1024, iterations: 1)],
      runs: 1,
      inIsolate: false,
      log: lines.add,
      calibrate: () async => 1000,
    );
    expect(results, hasLength(2));
    expect(results.first.implementation, contains('Pbkdf2'));
    expect(lines.join('\n'), contains('PBKDF2-SHA256: about'));
    expect(lines.last, contains('PinVault would choose 1k iterations'));
  });
}
