import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import '../viewmodels/directions_viewmodel.dart';
import '../viewmodels/map_viewmodel.dart';
import '../widgets/current_location_layer.dart';
import '../widgets/current_location_layer.dart';

class DirectionsView extends StatelessWidget {
  const DirectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Directions & Routes')),
      body: Consumer<DirectionsViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                color: Colors.white,
                child: Column(
                  children: [
                    const Text('Tap on the map to set Origin and Destination.'),
                    if (viewModel.isRouting)
                      const LinearProgressIndicator(),
                    if (viewModel.currentRoute != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              'Distance: ${(viewModel.currentRoute!.distance / 1000).toStringAsFixed(2)} km',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Duration: ${(viewModel.currentRoute!.duration / 60).toStringAsFixed(0)} mins',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: FlutterMap(
                  mapController: viewModel.mapController,
                  options: MapOptions(
                    initialCenter: viewModel.mapCenter,
                    initialZoom: 13.0,
                    onTap: (tapPosition, point) => viewModel.handleMapTap(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.maps_app',
                    ),
                    if (viewModel.currentRoute != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: viewModel.currentRoute!.polylinePoints,
                            color: Colors.blue,
                            strokeWidth: 4.0,
                          )
                        ],
                      ),
                    MarkerLayer(markers: viewModel.activeMarkers),
                    const CurrentLocationLayer(),
                  ],
                ),
              ),
              if (viewModel.currentRoute != null && viewModel.currentRoute!.steps.isNotEmpty)
                Expanded(
                  flex: 1,
                  child: ListView.builder(
                    itemCount: viewModel.currentRoute!.steps.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(viewModel.currentRoute!.steps[index]),
                      );
                    },
                  ),
                )
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final loc = context.read<MapViewModel>().currentLocation;
          if (loc != null) {
            context.read<DirectionsViewModel>().mapController.move(loc, 15.0);
          }
        },
        child: const Icon(Icons.gps_fixed),
      ),
    );
  }
}
