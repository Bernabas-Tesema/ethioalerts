import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  ProfileNotifier(this._ref) : super(const AsyncLoading()) { fetch(); }
  final Ref _ref;
  Future<void> fetch() async {
    try {
      final response = await _ref.read(dioProvider).get(ApiEndpoints.me);
      final raw = response.data is Map && response.data['data'] is Map ? response.data['data'] : response.data;
      state = AsyncData(Map<String, dynamic>.from(raw as Map));
    } catch (e, st) { state = AsyncError(e, st); }
  }
  Future<void> update(Map<String, dynamic> values) async {
    final response = await _ref.read(dioProvider).patch(ApiEndpoints.me, data: values);
    final raw = response.data is Map && response.data['data'] is Map ? response.data['data'] : response.data;
    state = AsyncData(Map<String, dynamic>.from(raw as Map));
  }
}
final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<Map<String, dynamic>>>((ref) => ProfileNotifier(ref));
