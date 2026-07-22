import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

List<Map<String, dynamic>> _list(dynamic data) {
  final raw = data is Map && data['data'] is List ? data['data'] : data;
  return raw is List ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
}

final nearbyResourcesProvider = FutureProvider.family<List<Map<String, dynamic>>, ({double lat, double lng})>((ref, point) async {
  final response = await ref.read(dioProvider).get(ApiEndpoints.nearbyResources, queryParameters: {'lat': point.lat, 'lng': point.lng, 'km': 20});
  return _list(response.data);
});
final dangerZonesProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>((ref, region) async {
  final response = await ref.read(dioProvider).get(ApiEndpoints.dangerZones, queryParameters: {if (region != null) 'region': region});
  return _list(response.data);
});
