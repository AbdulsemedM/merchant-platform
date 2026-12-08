import 'package:flutter_test/flutter_test.dart';
import 'package:stock_mobile/core/auth/pin_vault.dart';

void main() {
  late DateTime now;
  late InMemoryPinStorage storage;
  late PinVault vault;

  setUp(() {
    now = DateTime.utc(2026, 12, 8, 9);
    storage = InMemoryPinStorage();
    vault = PinVault(storage: storage, iterations: 1000, clock: () => now);
  });

  test('accepts 4 to 6 digits only', () async {
    expect(isValidPin('123'), isFalse);
    expect(isValidPin('1234'), isTrue);
    expect(isValidPin('123456'), isTrue);
    expect(isValidPin('1234567'), isFalse);
    expect(isValidPin('12a4'), isFalse);
    await expectLater(vault.setPin('u1', '12'), throwsArgumentError);
  });

  test('stores a salted hash, never the PIN', () async {
    await vault.setPin('u1', '1234');
    await vault.setPin('u2', '1234');
    final a = storage.records['u1']!, b = storage.records['u2']!;
    expect(a.toJson().values, isNot(contains('1234')));
    expect(a.salt, isNot(b.salt));
    expect(a.hash, isNot(b.hash));
    expect(await vault.check('u1', '1234'), isA<PinOk>());
    expect(await vault.check('u1', '4321'), isA<PinWrong>());
  });

  test('pauses from the fifth wrong PIN, doubling, and disables at the tenth', () async {
    expect(pauseAfter(4), isNull);
    expect(pauseAfter(5), const Duration(seconds: 30));
    expect(pauseAfter(6), const Duration(seconds: 60));
    expect(pauseAfter(9), const Duration(seconds: 480));

    await vault.setPin('u1', '1234');
    for (var i = 1; i <= 4; i++) {
      expect(await vault.check('u1', '0000'), isA<PinWrong>().having((r) => r.lockedUntil, 'pause', isNull));
    }
    final fifth = await vault.check('u1', '0000');
    expect(fifth, isA<PinWrong>().having((r) => r.lockedUntil, 'pause', now.add(const Duration(seconds: 30))));

    // While paused even the right PIN is not checked.
    expect(await vault.check('u1', '1234'), isA<PinLocked>());

    for (var i = 6; i <= 9; i++) {
      now = now.add(const Duration(hours: 1));
      expect(await vault.check('u1', '0000'), isA<PinWrong>());
    }
    now = now.add(const Duration(hours: 1));
    expect(await vault.check('u1', '0000'), isA<PinDisabled>());
    expect(await vault.hasPin('u1'), isFalse);
  });

  test('the right PIN resets the count', () async {
    await vault.setPin('u1', '1234');
    for (var i = 0; i < 4; i++) {
      await vault.check('u1', '0000');
    }
    expect(await vault.check('u1', '1234'), isA<PinOk>());
    expect(storage.records['u1']!.failures, 0);
    expect(await vault.check('u1', '0000'), isA<PinWrong>().having((r) => r.lockedUntil, 'pause', isNull));
  });
}
