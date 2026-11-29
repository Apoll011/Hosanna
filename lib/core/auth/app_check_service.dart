import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Thin wrapper around [FirebaseAppCheck] so tests and unsupported platforms
/// (Linux, Windows, Web) treat App Check as a safe no-op.
class AppCheckService {
  bool _available = false;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get isAvailable => _available && isSupported;

  /// Activates Firebase App Check for Android (Play Integrity / Debug) and iOS
  /// (App Attest with DeviceCheck fallback / Debug) after `Firebase.initializeApp`.
  Future<void> activate() async {
    if (!isSupported) return;
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
    _available = true;
  }

  /// Returns a fresh Firebase App Check token, or `null` when unavailable.
  Future<String?> getToken() async {
    if (!isAvailable) return null;
    try {
      final token = await FirebaseAppCheck.instance.getToken();
      return (token != null && token.isNotEmpty) ? token : null;
    } catch (e) {
      debugPrint('App Check token unavailable: $e');
      return null;
    }
  }
}
