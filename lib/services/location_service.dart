import 'package:geolocator/geolocator.dart';

class LocationSnapshot {
  final double latitude;
  final double longitude;
  final bool isLiveGps;
  final String statusMessage;

  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.isLiveGps,
    required this.statusMessage,
  });

  /// Default fallback coordinates (Melaka / Jasin — matches assignment PDF).
  static const LocationSnapshot fallback = LocationSnapshot(
    latitude: 2.3115,
    longitude: 102.3218,
    isLiveGps: false,
    statusMessage: 'Using default coordinates (enable GPS for live location)',
  );
}

class LocationService {
  /// Requests location permission if needed and returns the device's current GPS position.
  /// Falls back gracefully to default coordinates when GPS is unavailable or denied.
  static Future<LocationSnapshot> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationSnapshot(
          latitude: 2.3115,
          longitude: 102.3218,
          isLiveGps: false,
          statusMessage: 'Location services disabled — using default location',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationSnapshot(
          latitude: 2.3115,
          longitude: 102.3218,
          isLiveGps: false,
          statusMessage: 'Location permission denied — using default location',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      return LocationSnapshot(
        latitude: position.latitude,
        longitude: position.longitude,
        isLiveGps: true,
        statusMessage: 'Live GPS acquired',
      );
    } catch (_) {
      return LocationSnapshot.fallback;
    }
  }
}
