import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../utils/api_service.dart';

class LocationService {
  static Timer? _timer;
  static bool _isTracking = false;

  static Future<void> startTracking(String touristId) async {
    if (_isTracking) {
      print("Tracking already active. Not starting again.");
      return;
    }

    _isTracking = true;
    print(" Starting continuous tracking for: $touristId");

    _timer?.cancel();

    _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      try {
        Position pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        await ApiService().sendLocation(
          touristId: touristId,
          lat: pos.latitude,
          lng: pos.longitude,
        );

        print("Location sent: ${pos.latitude}, ${pos.longitude}");
      } catch (e) {
        print("⚠ Error sending location: $e");
      }
    });
  }

  static void stopTracking() {
    print("Tracking stopped");
    _timer?.cancel();
    _timer = null;
    _isTracking = false;
  }
}
