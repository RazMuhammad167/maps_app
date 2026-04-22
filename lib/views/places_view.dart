import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import '../viewmodels/places_viewmodel.dart';
import '../viewmodels/map_viewmodel.dart';
import '../widgets/current_location_layer.dart';
import '../widgets/current_location_layer.dart';

class PlacesView extends StatelessWidget {
  const PlacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Places & Search')),
      body: Consumer<PlacesViewModel>(
        builder: (context, viewModel, child) {
          return Stack(
            children: [
              FlutterMap(
                mapController: viewModel.mapController,
                options: MapOptions(
                  initialCenter: viewModel.mapCenter,
                  initialZoom: 13.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.maps_app',
                  ),
                  MarkerLayer(markers: viewModel.markers),
                  const CurrentLocationLayer(),
                ],
              ),
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Search places...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) {
                        if (val.length > 2) {
                          viewModel.searchPlaces(val);
                        }
                      },
                    ),
                    if (viewModel.isSearching)
                      const Card(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator())),
                    if (viewModel.searchResults.isNotEmpty)
                      Card(
                        margin: const EdgeInsets.only(top: 5),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: viewModel.searchResults.length,
                          itemBuilder: (context, index) {
                            final place = viewModel.searchResults[index];
                            return ListTile(
                              leading: const Icon(Icons.location_city),
                              title: Text(place.displayName),
                              onTap: () => viewModel.selectPlace(place),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                bottom: 20,
                left: 10,
                right: 10,
                child: SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildCategoryBtn(context, viewModel, "Restaurants", Icons.restaurant, "restaurant"),
                      _buildCategoryBtn(context, viewModel, "Cafes", Icons.local_cafe, "cafe"),
                      _buildCategoryBtn(context, viewModel, "ATMs", Icons.atm, "atm"),
                      _buildCategoryBtn(context, viewModel, "Parks", Icons.park, "park"),
                      _buildCategoryBtn(context, viewModel, "Gas Stations", Icons.local_gas_station, "fuel"),
                    ],
                  ),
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
            context.read<PlacesViewModel>().mapController.move(loc, 15.0);
          }
        },
        child: const Icon(Icons.gps_fixed),
      ),
    );
  }

  Widget _buildCategoryBtn(BuildContext context, PlacesViewModel vm, String title, IconData icon, String query) {
    return Card(
      child: InkWell(
        onTap: () => vm.fetchNearby(query),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
