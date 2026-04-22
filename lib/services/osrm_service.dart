import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class OsrmRouteModel {
  final List<LatLng> polylinePoints;
  final double distance;
  final double duration;
  final List<String> steps;

  OsrmRouteModel({
    required this.polylinePoints,
    required this.distance,
    required this.duration,
    required this.steps,
  });
}

class OsrmService {
  static const String _baseUrl = 'http://router.project-osrm.org/route/v1/driving';

  static Future<OsrmRouteModel?> getRoute(LatLng origin, LatLng destination) async {
    final uri = Uri.parse(
      '$_baseUrl/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}?overview=full&geometries=geojson&steps=true'
    );
    
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          
          final geometry = route['geometry']['coordinates'] as List;
          final List<LatLng> points = geometry.map((coord) {
            return LatLng(coord[1].toDouble(), coord[0].toDouble());
          }).toList();

          final double distance = route['distance']?.toDouble() ?? 0.0;
          final double duration = route['duration']?.toDouble() ?? 0.0;
          
          List<String> stepsList = [];
          if (route['legs'] != null && route['legs'].isNotEmpty) {
            final steps = route['legs'][0]['steps'] as List;
            for (var step in steps) {
              if (step['maneuver'] != null && step['maneuver']['instruction'] != null) {
                // By default OSRM provides some maneuver details but we can parse names
                String type = step['maneuver']['type'] ?? '';
                String modifier = step['maneuver']['modifier'] ?? '';
                String name = step['name'] ?? '';
                if (name.isNotEmpty) {
                  stepsList.add('$type $modifier onto $name');
                } else {
                  stepsList.add('$type $modifier');
                }
              }
            }
          }

          return OsrmRouteModel(
            polylinePoints: points,
            distance: distance,
            duration: duration,
            steps: stepsList,
          );
        }
      }
    } catch (e) {
      debugPrint("OSRM routing error: $e");
    }
    return null;
  }
}
