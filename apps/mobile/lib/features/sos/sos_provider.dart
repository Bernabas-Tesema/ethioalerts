import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

class SosNotifier extends StateNotifier<String?> {
  SosNotifier(this._ref) : super(null);
  final Ref _ref;

  Future<String> createSos({required double lat, required double lng, String? message}) async {
    final response = await _ref.read(dioProvider).post(ApiEndpoints.sos, data: {
      'lat': lat, 'lng': lng, if (message != null && message.isNotEmpty) 'message': message,
    });
    final data = response.data is Map && response.data['data'] is Map ? response.data['data'] : response.data;
    final id = (data as Map)['id'].toString();
    state = id;
    return id;
  }

  Future<void> cancelSos() async {
    if (state == null) return;
    await _ref.read(dioProvider).patch(ApiEndpoints.cancelSos(state!));
    state = null;
  }

  Future<void> safeCheckIn({double? lat, double? lng, String? message}) async {
    await _ref.read(dioProvider).post(ApiEndpoints.safeCheckIn, data: {
      if (lat != null) 'lat': lat, if (lng != null) 'lng': lng, if (message != null && message.isNotEmpty) 'message': message,
    });
    state = null;
  }
}

final sosProvider = StateNotifierProvider<SosNotifier, String?>((ref) => SosNotifier(ref));
