
import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static const String addressKey =
      'aig_selected_address';

  static final geo.Geocoding geocoding =
      geo.Geocoding();

  // ================= GET SAVED LOCATION =================

  static Future<String?> getSavedLocation() async {
    final prefs =
        await SharedPreferences.getInstance();

    return prefs.getString(addressKey);
  }

  // ================= SAVE LOCATION =================

  static Future<void> saveLocation(
    String address,
  ) async {
    final value = address.trim();

    if (value.isEmpty) {
      throw ArgumentError(
        'Address cannot be empty',
      );
    }

    final prefs =
        await SharedPreferences.getInstance();

    final saved = await prefs.setString(
      addressKey,
      value,
    );

    if (!saved) {
      throw StateError(
        'Unable to save location',
      );
    }
  }

  // ================= CLEAR LOCATION =================

  static Future<void> clearLocation() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.remove(addressKey);
  }

  // ================= CHECK GPS =================

  static Future<bool> isLocationEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  // ================= CHECK PERMISSION =================

  static Future<LocationPermission>
      checkPermission() async {
    return Geolocator.checkPermission();
  }

  // ================= REQUEST PERMISSION =================

  static Future<LocationPermission>
      requestPermission() async {
    return Geolocator.requestPermission();
  }

  // ================= OPEN GPS SETTINGS =================

  static Future<bool> openLocationSettings() async {
    return Geolocator.openLocationSettings();
  }

  // ================= OPEN APP SETTINGS =================

  static Future<bool> openAppSettings() async {
    return Geolocator.openAppSettings();
  }

  // ================= GET CURRENT GPS POSITION =================

  static Future<Position> getCurrentPosition() async {
    final enabled = await isLocationEnabled();

    if (!enabled) {
      throw StateError(
        'Location is turned off',
      );
    }

    final permission = await checkPermission();

    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw StateError(
        'Location permission is required',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 25),
      ),
    );
  }

  // ================= FORMAT ADDRESS =================

  static String formatAddress(
    geo.Placemark place,
  ) {
    final parts = <String>{};

    final values = [
      place.street,
      place.subLocality,
      place.locality,
      place.administrativeArea,
      place.postalCode,
      place.country,
    ];

    for (final value in values) {
      if (value != null &&
          value.trim().isNotEmpty) {
        parts.add(value.trim());
      }
    }

    return parts.join(', ');
  }

  // ================= GPS TO REAL ADDRESS =================

  static Future<String> getCurrentAddress() async {
    final position = await getCurrentPosition();

    final placemarks = await geocoding
        .placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        )
        .timeout(
          const Duration(seconds: 20),
        );

    if (placemarks.isEmpty) {
      throw StateError(
        'Unable to find your address',
      );
    }

    final address = formatAddress(
      placemarks.first,
    );

    if (address.isEmpty) {
      throw StateError(
        'Unable to find your address',
      );
    }

    return address;
  }

  // ================= SEARCH ADDRESS =================

  static Future<List<String>> searchAddress(
    String query,
  ) async {
    final text = query.trim();

    if (text.length < 3) {
      return [];
    }

    final locations = await geocoding
        .locationFromAddress(text)
        .timeout(
          const Duration(seconds: 20),
        );

    final addresses = <String>{};

    for (final location in locations.take(5)) {
      final places = await geocoding
          .placemarkFromCoordinates(
            location.latitude,
            location.longitude,
          )
          .timeout(
            const Duration(seconds: 15),
          );

      for (final place in places.take(1)) {
        final address = formatAddress(place);

        if (address.isNotEmpty) {
          addresses.add(address);
        }
      }
    }

    return addresses.toList();
  }
}
