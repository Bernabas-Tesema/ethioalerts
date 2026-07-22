import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppPosition {
  const AppPosition(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

final currentPositionProvider = FutureProvider<AppPosition>((_) => LocationService().getCurrentPosition());

class LocationService {
  static const fallback = AppPosition(9.03, 38.74);

  Future<AppPosition> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return fallback;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return fallback;
    try {
      final point = await Geolocator.getCurrentPosition();
      return AppPosition(point.latitude, point.longitude);
    } catch (_) {
      return fallback;
    }
  }
}
