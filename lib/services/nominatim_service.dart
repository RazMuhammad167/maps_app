import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';
import 'package:latlong2/latlong.dart';

class NominatimService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  static Future<List<PlaceModel>> searchPlaces(String query) async {
    final uri = Uri.parse('$_baseUrl/search?q=$query&format=json&addressdetails=1&limit=10');
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => PlaceModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching places: $e");
    }
    return [];
  }

  static Future<List<PlaceModel>> searchNearby(LatLng center, String amenity) async {
    // A simple nearby search utilizing Nominatim tag search. 
    // This looks for amenities like 'restaurant', 'cafe' within a viewbox.
    final left = center.longitude - 0.05;
    final bottom = center.latitude - 0.05;
    final right = center.longitude + 0.05;
    final top = center.latitude + 0.05;
    
    final uri = Uri.parse('$_baseUrl/search?q=$amenity&format=json&bounded=1&viewbox=$left,$top,$right,$bottom&limit=15');
    
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => PlaceModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching nearby: $e");
    }
    return [];
  }
}
