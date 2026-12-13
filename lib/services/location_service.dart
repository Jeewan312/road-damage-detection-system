import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double? latitude;
  final double? longitude;
  final String? error;

  const LocationResult.success(this.latitude, this.longitude) : error = null;
  const LocationResult.failure(this.error)
      : latitude = null,
        longitude = null;

  bool get ok => latitude != null && longitude != null;
}

class LocationService {
  static Future<LocationResult> getCurrent() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return const LocationResult.failure(
        'Location is turned off. Please turn on GPS and try again.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return const LocationResult.failure(
        'Location permission was denied.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult.failure(
        'Location permission is blocked. Enable it in the phone settings.',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult.success(position.latitude, position.longitude);
    } catch (_) {
      return const LocationResult.failure(
        'Could not get your location. Move to an open area and try again.',
      );
    }
  }
}