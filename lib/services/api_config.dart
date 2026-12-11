import 'package:flutter/foundation.dart';

/// Alamat backend. Port harus sama dengan PORT di .env backend.
///
/// - Chrome (web)         -> http://localhost:8080
/// - Emulator Android     -> http://10.0.2.2:8080 (alias localhost komputer)
/// - HP asli (satu WiFi)  -> jalankan dengan:
///   flutter run --dart-define=API_URL=http://192.168.x.x:8080
class ApiConfig {
  static const String _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:8080';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}
