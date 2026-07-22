import 'package:flutter/foundation.dart';

abstract final class Env {
  /// Override at run time:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000/api/v1
  static const _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// PC LAN IP — update if your Wi‑Fi/hotspot IP changes (ipconfig → IPv4).
  /// Phone and PC must be on the same network.
  static const _lanHost = '192.168.8.228';

  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;

    if (kIsWeb) {
      return 'http://localhost:3000/api/v1';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Physical device: PC LAN IP. Emulator: use --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
        return 'http://$_lanHost:3000/api/v1';
      case TargetPlatform.iOS:
        return 'http://$_lanHost:3000/api/v1';
      default:
        return 'http://127.0.0.1:3000/api/v1';
    }
  }
}
