import 'dart:io';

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

  Future<void> openMap(double latitude, double longitude, {String? label}) async {
    final encodedLabel =
        label != null && label.trim().isNotEmpty ? Uri.encodeComponent(label.trim()) : '';
    final List<Uri> candidates = Platform.isIOS
        ? [
            Uri.parse('comgooglemaps://?daddr=$latitude,$longitude&directionsmode=driving'),
            Uri.parse('https://maps.apple.com/?daddr=$latitude,$longitude&dirflg=d'),
            Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'),
          ]
        : [
            Uri.parse('google.navigation:q=$latitude,$longitude'),
            Uri.parse(
              encodedLabel.isNotEmpty
                  ? 'geo:$latitude,$longitude?q=$latitude,$longitude($encodedLabel)'
                  : 'geo:$latitude,$longitude?q=$latitude,$longitude',
            ),
            Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'),
          ];

    await _launchFirstAvailable(candidates);
  }

  Future<void> openMapQuery(String addressQuery) async {
    final trimmed = addressQuery.trim();
    if (trimmed.isEmpty) {
      throw 'No address available for maps.';
    }
    final googleMapsWebUri = Uri.https(
      'www.google.com',
      '/maps/search/',
      {'api': '1', 'query': trimmed},
    );
    final List<Uri> candidates = Platform.isIOS
        ? [
            Uri(
              scheme: 'comgooglemaps',
              host: '',
              queryParameters: {'q': trimmed},
            ),
            googleMapsWebUri,
          ]
        : [
            googleMapsWebUri,
            Uri(
              scheme: 'geo',
              path: '0,0',
              queryParameters: {'q': trimmed},
            ),
          ];

    await _launchFirstAvailable(candidates);
  }

  Future<void> _launchFirstAvailable(List<Uri> candidates) async {
    for (final uri in candidates) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
      } catch (_) {}
    }

    for (final uri in candidates) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (launched) return;
      } catch (_) {}
    }

    throw 'Could not open the map.';
  }
}
