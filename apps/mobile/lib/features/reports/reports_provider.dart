import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

class ReportsNotifier extends StateNotifier<bool> {
  ReportsNotifier(this._ref) : super(false);
  final Ref _ref;
  Future<void> submitReport(Map<String, dynamic> report) async {
    state = true;
    try {
      await _ref.read(dioProvider).post(ApiEndpoints.reports, data: report);
    } finally {
      state = false;
    }
  }
}
final reportsProvider = StateNotifierProvider<ReportsNotifier, bool>((ref) => ReportsNotifier(ref));
