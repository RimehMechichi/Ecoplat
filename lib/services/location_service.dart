import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/core.dart';

class LocationService {
  // Use the API key from AppConstants
  final String apiKey = AppConstants.tomTomApiKey;

  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<Map<String, String>?> getAddressFromLatLng(
    double lat,
    double lon,
  ) async {
    final url = Uri.parse(
      "https://api.tomtom.com/search/2/reverseGeocode/$lat,$lon.json?key=$apiKey&language=fr-FR",
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["addresses"] != null && data["addresses"].isNotEmpty) {
          final address = data["addresses"][0]["address"];
          return {
            "street": address["streetName"] ?? "",
            "city": address["municipality"] ?? "",
            "country": address["country"] ?? "",
          };
        }
      }
      logger.w('Reverse geocoding failed with status: ${response.statusCode}');
      return null;
    } catch (e) {
      logger.e('Error in reverse geocoding: $e');
      return null;
    }
  }

  Future<LatLng?> getLatLngFromAddress(String address) async {
    final url = Uri.parse(
      'https://api.tomtom.com/search/2/search/$address.json?key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          final pos = data['results'][0]['position'];
          return LatLng(pos['lat'], pos['lon']);
        }
      }
      logger.w('Geocoding failed with status: ${response.statusCode}');
      return null;
    } catch (e) {
      logger.e('Error in geocoding: $e');
      return null;
    }
  }
}