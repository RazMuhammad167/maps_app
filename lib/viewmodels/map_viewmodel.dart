import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';

class MapViewModel extends ChangeNotifier {
  final MapController mapController = MapController();
  LatLng initialCenter = const LatLng(51.509364, -0.128928); // Default to London
  LatLng? currentLocation;
  List<Marker> markers = [];
  bool isLoadingLocation = false;

  MapViewModel() {
    _initializeLocation();
  }

  StreamSubscription<Position>? _positionStream;

  Future<void> _initializeLocation() async {
    isLoadingLocation = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      Position position = await Geolocator.getCurrentPosition();
      _updateCurrentLocation(position.latitude, position.longitude);
      mapController.move(initialCenter, 15.0);

      // Start continuous listening
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 2)
      ).listen((Position pos) {
        _updateCurrentLocation(pos.latitude, pos.longitude);
      });

    } catch (e) {
      debugPrint("Error initializing location: $e");
    } finally {
      isLoadingLocation = false;
      notifyListeners();
    }
  }

  void _updateCurrentLocation(double lat, double lng) {
    currentLocation = LatLng(lat, lng);
    initialCenter = currentLocation!;
    notifyListeners();
  }

  void moveToCurrentLocation() {
    if (currentLocation != null) {
      mapController.move(currentLocation!, 15.0);
    } else {
      _initializeLocation();
    }
  }

  void addMarker(LatLng point) {
    final marker = Marker(
      point: point,
      width: 40,
      height: 40,
      child: const Icon(
        Icons.location_on,
        color: Colors.red,
        size: 40,
      ),
    );
    markers.add(marker);
    notifyListeners();
  }
}
