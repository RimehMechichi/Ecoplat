import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:latlong2/latlong.dart';

import '../core/core.dart';
import '../features/localisation/models/travel_info.dart';

class RoutingService {
  static Future<TravelInfo?> getTravelInfo({
    required LatLng from,
    required LatLng to,
  }) async {
    try {
      final url = Uri.parse(
        '${AppConstants.osrmUrl}/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}'
        '?overview=simplified&geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        logger.w('OSRM API returned ${response.statusCode}');
        return null;
      }

      final data = json.decode(response.body);

      if (data['routes'] == null || data['routes'].isEmpty) {
        logger.w('No routes found');
        return null;
      }

      final route = data['routes'][0];
      final distanceMeters = route['distance']?.toDouble() ?? 0;
      final durationSeconds = route['duration']?.toDouble() ?? 0;

      // Calculate walking time using the constant
      final walkingMinutes = (distanceMeters / 1000 / AppConstants.walkingSpeedKmPerHour * 60).ceil();
      final drivingMinutes = (durationSeconds / 60).ceil();

      return TravelInfo(
        walkingMinutes: walkingMinutes,
        drivingMinutes: drivingMinutes,
        distanceKm: distanceMeters / 1000,
      );
    } catch (e) {
      logger.e('Error getting travel info: $e');
      return null;
    }
  }
}