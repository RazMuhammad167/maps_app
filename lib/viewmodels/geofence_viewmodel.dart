import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../services/geofence_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeofenceViewModel extends ChangeNotifier {
  final MapController mapController = MapController();
  LatLng mapCenter = const LatLng(51.509364, -0.128928);
  double currentRadius = 100.0;
  
  List<Geofence> get geofences => GeofenceService().activeGeofences;
  List<String> history = [];

  GeofenceViewModel() {
    _initService();
  }

  Future<void> _initService() async {
    await Permission.notification.request();
    await Permission.ignoreBatteryOptimizations.request();
    await GeofenceService().initialize();
    await loadHistory();

    try {
      Position position = await Geolocator.getCurrentPosition();
      mapCenter = LatLng(position.latitude, position.longitude);
      mapController.move(mapCenter, 13.0);
      notifyListeners();
    } catch (_) {}
  }

  void testGeofenceTrigger() {
    if (GeofenceService().activeGeofences.isNotEmpty) {
      GeofenceService().simulateGeofenceEntry(0);
      loadHistory();
    }
  }

  void addGeofence(LatLng center) {
    final gf = Geofence(center: center, radius: currentRadius);
    GeofenceService().addGeofence(gf);
    notifyListeners();
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    history = prefs.getStringList('geofence_history') ?? [];
    notifyListeners();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('geofence_history');
    history = [];
    notifyListeners();
  }
}
