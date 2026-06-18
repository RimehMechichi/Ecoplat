import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';


class LocationService {

  final String apiKey ="NSy70QKjR3Ze4pdPYPQc2GCvLYJ8M7TR";

/*
Future<bool> _ensureLocationReady() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    await Geolocator.openLocationSettings();
    return false;
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.denied) {
    return false;
  }

  if (permission == LocationPermission.deniedForever) {
    await Geolocator.openAppSettings();
    return false;
  }

  return true;
}

Future<Position?> getOneShotPosition() async {
  final ok = await _ensureLocationReady();
  if (!ok) return null;

  try {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  } catch (_) {
    return await Geolocator.getLastKnownPosition();
  }
}
*/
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


  Future<Map<String, String>?> getAddressFromLatLng(double lat, double lon) async {

    final url = Uri.parse(
        "https://api.tomtom.com/search/2/reverseGeocode/$lat,$lon.json?key=$apiKey&language=fr-FR");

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
    return null;
  }


  Future<LatLng?> getLatLngFromAddress(String address) async {
    final url = Uri.parse(
        'https://api.tomtom.com/search/2/search/$address.json?key=$apiKey'
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['results'] != null && data['results'].isNotEmpty) {
        final pos = data['results'][0]['position'];
        return LatLng(pos['lat'], pos['lon']);
      }
    }
    return null;
  }



}
