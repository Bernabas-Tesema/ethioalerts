import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/session.dart';
import '../../core/services/alert_voice_service.dart';
import '../../core/storage/local_storage.dart';

class AlertItem {
  const AlertItem({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.time,
    this.region,
    this.zone,
    this.woreda,
    this.kebele,
    this.isNational = false,
  });

  final String id;
  final String title;
  final String message;
  final String severity;
  final String time;
  final String? region;
  final String? zone;
  final String? woreda;
  final String? kebele;
  final bool isNational;

  String get placeLabel {
    if (isNational) return 'National';
    final parts = [kebele, woreda, zone, region].whereType<String>().where((e) => e.isNotEmpty);
    return parts.isEmpty ? 'Targeted area' : parts.join(', ');
  }

  /// True when this alert is aimed at a concrete place (not whole-country).
  bool get isPlaceSpecific => !isNational;

  /// True when the alert's place matches the signed-in user's National ID residence.
  bool matchesUserPlace(Map<String, dynamic>? user) {
    if (!isPlaceSpecific) return false;
    if (user == null) return false;

    bool eq(String? a, dynamic b) {
      if (a == null || a.isEmpty) return true; // alert not scoped to this level
      if (b == null) return false;
      return a.trim().toLowerCase() == b.toString().trim().toLowerCase();
    }

    if (region != null && region!.isNotEmpty && user['region'] == null) return false;
    return eq(region, user['region']) &&
        eq(zone, user['zone']) &&
        eq(woreda, user['woreda']) &&
        eq(kebele, user['kebele']);
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'id': id,
        'message': message,
        'severity': severity,
        'time': time,
        'region': region,
        'zone': zone,
        'woreda': woreda,
        'kebele': kebele,
        'isNational': isNational,
      };

  factory AlertItem.fromJson(Map<dynamic, dynamic> json) => AlertItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? 'Alert').toString(),
        message: (json['message'] ?? json['body'] ?? '').toString(),
        severity: (json['severity'] ?? 'information').toString(),
        time: (json['time'] ?? json['publishedAt'] ?? 'Now').toString(),
        region: json['region']?.toString(),
        zone: json['zone']?.toString(),
        woreda: json['woreda']?.toString(),
        kebele: json['kebele']?.toString(),
        isNational: json['isNational'] == true,
      );
}

final authStateProvider = StateProvider<bool>((_) => false);
final demoPhoneProvider = StateProvider<String>((_) => '0979858938');

final lowDataModeProvider =
    StateNotifierProvider<LowDataModeNotifier, bool>((_) => LowDataModeNotifier());

class LowDataModeNotifier extends StateNotifier<bool> {
  LowDataModeNotifier() : super(_readLowData());

  static bool _readLowData() {
    try {
      if (!Hive.isBoxOpen(LocalStorage.settingsBox)) return false;
      return LocalStorage.settings.get('lowDataMode', defaultValue: false) as bool;
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    try {
      if (Hive.isBoxOpen(LocalStorage.settingsBox)) {
        await LocalStorage.settings.put('lowDataMode', value);
      }
    } catch (_) {}
  }
}

final alertsProvider = FutureProvider<List<AlertItem>>((ref) async {
  const fallback = [
    AlertItem(
      id: 'offline-alert',
      title: 'Stay alert',
      message: 'No active emergency alerts for your registered place.',
      severity: 'safe',
      time: 'Now',
      isNational: true,
    ),
  ];

  try {
    final user = Session.user;
    final response = await ref.read(dioProvider).get(
      ApiEndpoints.alerts,
      queryParameters: {
        if (user?['region'] != null) 'region': user!['region'],
        if (user?['zone'] != null) 'zone': user!['zone'],
        if (user?['woreda'] != null) 'woreda': user!['woreda'],
        if (user?['kebele'] != null) 'kebele': user!['kebele'],
      },
    );
    final raw = response.data;
    final list = raw is List
        ? raw
        : (raw is Map && raw['data'] is List ? raw['data'] as List : <dynamic>[]);
    final values = list
        .whereType<Map>()
        .map((e) => AlertItem.fromJson(Map<dynamic, dynamic>.from(e)))
        .toList();

    for (final alert in values) {
      // Place-specific alerts for this user's location: auto siren 5s + voice.
      // Critical national alerts also get the siren.
      final forUserPlace = alert.matchesUserPlace(user);
      final criticalNational =
          alert.isNational && alert.severity.toUpperCase() == 'CRITICAL';
      if (!forUserPlace && !criticalNational) continue;
      if (alert.id == 'offline-alert' || alert.severity.toLowerCase() == 'safe') continue;

      // ignore: unawaited_futures
      AlertVoiceService.instance.speakAlert(
        id: alert.id,
        title: alert.title,
        message: alert.message,
        severity: alert.severity,
        place: alert.isNational ? null : alert.placeLabel,
        playSiren: forUserPlace || criticalNational,
      );
    }

    if (values.isEmpty) return fallback;
    try {
      if (Hive.isBoxOpen(LocalStorage.alertsBox)) {
        await LocalStorage.alerts.put('items', values.map((e) => e.toJson()).toList());
      }
    } catch (_) {}
    return values;
  } catch (_) {
    try {
      if (Hive.isBoxOpen(LocalStorage.alertsBox)) {
        final cached = LocalStorage.alerts.get('items');
        if (cached is List && cached.isNotEmpty) {
          return cached
              .whereType<Map>()
              .map((e) => AlertItem.fromJson(Map<dynamic, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (_) {}
    return fallback;
  }
});

final alertDetailsProvider = FutureProvider.family<AlertItem, String>((ref, id) async {
  final response = await ref.read(dioProvider).get(ApiEndpoints.alert(id));
  final raw =
      response.data is Map && response.data['data'] is Map ? response.data['data'] : response.data;
  return AlertItem.fromJson(Map<dynamic, dynamic>.from(raw as Map));
});
