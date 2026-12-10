import 'package:local_auth/local_auth.dart';

/// The phone's fingerprint (or other biometric) check, used as a shortcut for
/// the PIN on the lock screen. Like the PIN it only opens the app on this
/// phone; it never signs anyone in on the server.
///
/// Biometrics belong to the phone, not to a person in the app: anyone whose
/// fingerprint is saved on the phone passes. That's why it is opt-in per
/// person, with a warning, and the PIN always still works.
abstract interface class Biometrics {
  /// Whether this phone can check a biometric and has at least one saved.
  Future<bool> available();

  /// Shows the system prompt. True only when the biometric matched; false
  /// when it was cancelled, failed or isn't possible right now.
  Future<bool> authenticate(String reason);
}

class DeviceBiometrics implements Biometrics {
  DeviceBiometrics([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> available() async {
    try {
      return await _auth.canCheckBiometrics && (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on Exception {
      // No plugin, no hardware, locked out, cancelled: treat as no biometric.
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        // Not the phone's own PIN or pattern: whoever knows that could then
        // open any account on a shared phone.
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on Exception {
      // No plugin, no hardware, locked out, cancelled: treat as no biometric.
      return false;
    }
  }
}
