import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../services/nominatim_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class PlacesViewModel extends ChangeNotifier {
  List<PlaceModel> searchResults = [];
  List<PlaceModel> nearbyResults = [];
  bool isSearching = false;
  bool isNearbySearching = false;
  
  PlaceModel? selectedPlace;
  final MapController mapController = MapController();
  LatLng mapCenter = const LatLng(51.509364, -0.128928);
  List<Marker> markers = [];

  PlacesViewModel() {
    _initUserLocation();
  }

  Future<void> _initUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      mapCenter = LatLng(position.latitude, position.longitude);
      
      mapCenter = LatLng(position.latitude, position.longitude);
      
      mapController.move(mapCenter, 13.0);
      notifyListeners();
      
      // Auto fetch nearby restaurants once located by default
      fetchNearby("restaurant");
    } catch (_) {}
  }

  Future<void> searchPlaces(String query) async {
    if (query.isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }
    
    isSearching = true;
    notifyListeners();
    
    searchResults = await NominatimService.searchPlaces(query);
    
    isSearching = false;
    notifyListeners();
  }

  void selectPlace(PlaceModel place) {
    selectedPlace = place;
    mapCenter = LatLng(place.lat, place.lon);
    
    markers = [
      Marker(
        point: mapCenter,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_on, color: Colors.blue, size: 40),
      )
    ];
    
    // Clear search results so the dropdown hides
    searchResults = [];
    
    // Move map to the place
    mapController.move(mapCenter, 15.0);
    notifyListeners();
  }

  Future<void> fetchNearby(String amenity) async {
    isNearbySearching = true;
    notifyListeners();

    nearbyResults = await NominatimService.searchNearby(mapCenter, amenity);
    
    // Clear existing markers
    markers.clear();
    
    // Add markers for nearby results
    for (var place in nearbyResults) {
      markers.add(
        Marker(
          point: LatLng(place.lat, place.lon),
          width: 30,
          height: 30,
          child: const Icon(Icons.place, color: Colors.orange, size: 30),
        )
      );
    }
    
    isNearbySearching = false;
    notifyListeners();
  }
}
