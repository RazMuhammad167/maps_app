import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import '../viewmodels/geofence_viewmodel.dart';
import '../viewmodels/map_viewmodel.dart';
import '../services/geofence_service.dart';
import '../widgets/current_location_layer.dart';
import '../services/geofence_service.dart';

class GeofenceView extends StatelessWidget {
  const GeofenceView({super.key});

  void _showHistoryModal(BuildContext context, GeofenceViewModel viewModel) {
    viewModel.loadHistory();
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Geofence History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () {
                    viewModel.clearHistory();
                    Navigator.pop(context);
                  }),
                ],
              ),
              const Divider(),
              Expanded(
                child: Consumer<GeofenceViewModel>(
                  builder: (context, vm, child) {
                    if (vm.history.isEmpty) return const Center(child: Text('No events recorded yet.'));
                    return ListView.builder(
                      itemCount: vm.history.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(vm.history[index]),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geofencing'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Simulate Geofence 1 Entry',
            onPressed: () => context.read<GeofenceViewModel>().testGeofenceTrigger(),
          ),
          IconButton(
            icon: const Icon(Icons.history_edu),
            onPressed: () => _showHistoryModal(context, context.read<GeofenceViewModel>()),
          )
        ],
      ),
      body: Consumer<GeofenceViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    const Text('Radius:'),
                    Expanded(
                      child: Slider(
                        value: viewModel.currentRadius,
                        min: 50,
                        max: 1000,
                        divisions: 19,
                        label: '${viewModel.currentRadius.round()} m',
                        onChanged: (val) {
                          viewModel.currentRadius = val;
                          // In a strict provider setup, this should be done via a method like viewModel.setRadius(val) 
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8.0),
                child: Text('Tap map to define a geofence limit.'),
              ),
              Expanded(
                child: FlutterMap(
                  mapController: viewModel.mapController,
                  options: MapOptions(
                    initialCenter: viewModel.mapCenter,
                    initialZoom: 13.0,
                    onTap: (tapPosition, point) => viewModel.addGeofence(point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.maps_app',
                    ),
                    CircleLayer(
                      circles: viewModel.geofences.map((Geofence gf) {
                        return CircleMarker(
                          point: gf.center,
                          color: Colors.blue.withAlpha(76),
                          borderStrokeWidth: 2,
                          borderColor: Colors.blue,
                          useRadiusInMeter: true,
                          radius: gf.radius,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final loc = context.read<MapViewModel>().currentLocation;
          if (loc != null) {
            context.read<GeofenceViewModel>().mapController.move(loc, 15.0);
          }
        },
        child: const Icon(Icons.gps_fixed),
      ),
    );
  }
}
