import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

class TechnicianPosition {
  final double lat;
  final double lng;
  final num accuracyMeters;
  final String capturedAt;

  const TechnicianPosition({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
    required this.capturedAt,
  });
}

class LocationPermissionDeniedException implements Exception {
  final String message;
  const LocationPermissionDeniedException([
    this.message = 'Location permission denied',
  ]);

  @override
  String toString() => message;
}

class LocationService {
  static const MethodChannel _channel = MethodChannel('com.smartpool/location');

  Future<TechnicianPosition?> getCurrentLocation() async {
    try {
      final dynamic result = await _channel.invokeMethod('getCurrentLocation');
      if (result is Map) {
        final lat = _toDouble(result['lat']);
        final lng = _toDouble(result['lng']);
        if (lat == null || lng == null) return null;
        final accuracy = _toDouble(result['accuracyMeters']) ?? 0.0;
        return TechnicianPosition(
          lat: lat,
          lng: lng,
          accuracyMeters: accuracy,
          capturedAt: DateTime.now().toUtc().toIso8601String(),
        );
      }
    } on PlatformException catch (e) {
      if (e.code == 'PERMISSION_DENIED') {
        throw LocationPermissionDeniedException(
          e.message ?? 'Location permission denied',
        );
      }
      return null;
    } catch (_) {
      return null;
    }
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<List<Location>> getAddressFromString(String addressString) async {
    return await locationFromAddress(addressString);
  }

  Future<List<Placemark>> getAddressFromLatLng(
      double latitude, double longitude) async {
    return await placemarkFromCoordinates(latitude, longitude);
  }

  openMap(double latitude, double longitude) async {
    Uri uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not open the map.';
    }
  }
}
