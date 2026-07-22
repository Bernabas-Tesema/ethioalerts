import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

class NotificationsNotifier extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  NotificationsNotifier(this._ref) : super(const AsyncLoading()) { load(); }
  final Ref _ref;
  Future<void> load() async {
    try {
      final response = await _ref.read(dioProvider).get(ApiEndpoints.notifications);
      final raw = response.data is Map && response.data['data'] is List ? response.data['data'] : response.data;
      state = AsyncData(raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : []);
    } catch (e, st) { state = AsyncError(e, st); }
  }
  Future<void> markRead(String id) async {
    await _ref.read(dioProvider).patch(ApiEndpoints.notificationRead(id));
    state.whenData((items) => state = AsyncData(items.map((e) => e['id'].toString() == id ? {...e, 'read': true} : e).toList()));
  }
}
final notificationsProvider = StateNotifierProvider<NotificationsNotifier, AsyncValue<List<Map<String, dynamic>>>>((ref) => NotificationsNotifier(ref));
