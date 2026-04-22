import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Geofence {
  final LatLng center;
  final double radius;

  Geofence({required this.center, required this.radius});
}

class GeofenceService {
  static final GeofenceService _instance = GeofenceService._internal();
  factory GeofenceService() => _instance;
  GeofenceService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  
  List<Geofence> activeGeofences = [];
  Map<int, bool> insideStatus = {};
  StreamSubscription<Position>? _positionStream;

  Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await flutterLocalNotificationsPlugin.initialize(settings: initializationSettings);

    _startTracking();
  }

  void addGeofence(Geofence geofence) {
    activeGeofences.add(geofence);
    insideStatus[activeGeofences.length - 1] = false;
  }

  void _startTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    
    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      _checkGeofences(position);
    });
  }

  void _checkGeofences(Position currentPosition) {
    for (int i = 0; i < activeGeofences.length; i++) {
      final fence = activeGeofences[i];
      final distance = Geolocator.distanceBetween(
        currentPosition.latitude, currentPosition.longitude,
        fence.center.latitude, fence.center.longitude,
      );

      final isInside = distance <= fence.radius;
      final wasInside = insideStatus[i] ?? false;

      if (isInside && !wasInside) {
        insideStatus[i] = true;
        _sendNotification('Geofence Entered', 'You entered geofence ${i + 1}');
        _logHistory('Entered Geofence ${i + 1}');
      } else if (!isInside && wasInside) {
        insideStatus[i] = false;
        _sendNotification('Geofence Exited', 'You exited geofence ${i + 1}');
        _logHistory('Exited Geofence ${i + 1}');
      }
    }
  }

  void simulateGeofenceEntry(int index) {
    if (index >= 0 && index < activeGeofences.length) {
      insideStatus[index] = true;
      _sendNotification('Geofence Entered (Simulated)', 'You entered geofence ${index + 1}');
      _logHistory('Simulated Entry Geofence ${index + 1}');
    }
  }

  Future<void> _sendNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'geofence_channel', 'Geofence Notifications',
      importance: Importance.max, priority: Priority.high, showWhen: false);
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
        id: 0, title: title, body: body, notificationDetails: platformChannelSpecifics);
  }

  Future<void> _logHistory(String logStr) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList('geofence_history') ?? [];
    history.add('${DateTime.now().toIso8601String()}: $logStr');
    await prefs.setStringList('geofence_history', history);
  }

  void dispose() {
    _positionStream?.cancel();
  }
}
