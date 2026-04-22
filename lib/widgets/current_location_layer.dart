import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import '../viewmodels/map_viewmodel.dart';

class CurrentLocationLayer extends StatelessWidget {
  const CurrentLocationLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MapViewModel>(
      builder: (context, mapViewModel, child) {
        if (mapViewModel.currentLocation == null) {
          return const MarkerLayer(markers: []);
        }
        return MarkerLayer(
          markers: [
            Marker(
              point: mapViewModel.currentLocation!,
              width: 60,
              height: 60,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue.withAlpha(50),
                ),
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(50),
                          blurRadius: 4,
                          spreadRadius: 1,
                        )
                      ]
                    ),
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
