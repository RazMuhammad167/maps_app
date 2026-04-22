import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/map_viewmodel.dart';
import '../viewmodels/places_viewmodel.dart';
import '../viewmodels/directions_viewmodel.dart';
import '../viewmodels/geofence_viewmodel.dart';
import '../views/splash_view.dart';

void main() {
  runApp(const MapsApp());
}

class MapsApp extends StatelessWidget {
  const MapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MapViewModel()),
        ChangeNotifierProvider(create: (_) => PlacesViewModel()),
        ChangeNotifierProvider(create: (_) => DirectionsViewModel()),
        ChangeNotifierProvider(create: (_) => GeofenceViewModel()),
      ],
      child: MaterialApp(
        title: 'Open Source Maps App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const SplashView(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
