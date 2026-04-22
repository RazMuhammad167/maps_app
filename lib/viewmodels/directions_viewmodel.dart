import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/osrm_service.dart';

class DirectionsViewModel extends ChangeNotifier {
  final MapController mapController = MapController();
  LatLng mapCenter = const LatLng(51.509364, -0.128928);
  
  LatLng? origin;
  LatLng? destination;
  
  OsrmRouteModel? currentRoute;
  bool isRouting = false;

  DirectionsViewModel() {
    _initUserLocation();
  }

  Future<void> _initUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      mapCenter = LatLng(position.latitude, position.longitude);
      mapController.move(mapCenter, 13.0);
      notifyListeners();
    } catch (_) {}
  }

  void handleMapTap(LatLng point) async {
    if (origin == null) {
      origin = point;
      notifyListeners();
    } else if (destination == null) {
      destination = point;
      notifyListeners();
      await fetchRoute();
    } else {
      // Reset
      origin = point;
      destination = null;
      currentRoute = null;
      notifyListeners();
    }
  }

  Future<void> fetchRoute() async {
    if (origin == null || destination == null) return;
    
    isRouting = true;
    notifyListeners();

    currentRoute = await OsrmService.getRoute(origin!, destination!);
    
    if (currentRoute != null) {
      // Adjust bounds
      final bounds = LatLngBounds.fromPoints(currentRoute!.polylinePoints);
      mapController.fitCamera(CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)));
    }

    isRouting = false;
    notifyListeners();
  }

  List<Marker> get activeMarkers {
    List<Marker> m = [];
    if (origin != null) {
      m.add(Marker(
        point: origin!,
        child: const Icon(Icons.location_on, color: Colors.green, size: 40),
      ));
    }
    if (destination != null) {
      m.add(Marker(
        point: destination!,
        child: const Icon(Icons.location_on, color: Colors.red, size: 40),
      ));
    }
    return m;
  }
}
