import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/station.dart';
import '../providers/location_provider.dart';
import '../providers/search_filter_provider.dart';
import '../widgets/stations_map_widget.dart';
import '../widgets/stations_list_widget.dart';
import '../widgets/search_and_filter_bar.dart';
import '../config/app_colors.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider.notifier).init();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationState = ref.watch(locationProvider);
    final stationsAsync = ref.watch(filteredStationsProvider);

    return Scaffold(
      // Suppression de l'AppBar classique pour un look plus moderne "Plein écran"
      body: stationsAsync.when(
        data: (stations) => _buildModernBody(locationState, stations),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Erreur: $err")),
      ),
      // Bouton de localisation repositionné pour ne pas gêner
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(locationProvider.notifier).refreshLocation(),
        mini: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        child: const Icon(Icons.my_location),
      ),
    );
  }

  Widget _buildModernBody(LocationState locationState, List<Station> stations) {
    if (locationState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final userLat =
        locationState.position?.latitude ?? 9.5092; // Conakry par défaut
    final userLng = locationState.position?.longitude ?? -13.7122;

    final userPos = locationState.position;
    final List<Station> nearestStations;
    if (userPos == null) {
      nearestStations = stations;
    } else {
      final sorted = List<Station>.from(stations);
      sorted.sort((a, b) {
        final distA = Geolocator.distanceBetween(
            userPos.latitude, userPos.longitude, a.lat, a.lng);
        final distB = Geolocator.distanceBetween(
            userPos.latitude, userPos.longitude, b.lat, b.lng);
        return distA.compareTo(distB);
      });
      nearestStations = sorted.take(20).toList();
    }

    return Stack(
      children: [
        // 1. LA CARTE (Fond principal)
        Positioned.fill(
          child: StationsMapWidget(
            userLat: userLat,
            userLng: userLng,
            stations: nearestStations,
          ),
        ),

        // 2. BARRE DE RECHERCHE FLOTTANTE (En haut)
        Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 15,
          right: 15,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(26),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: SearchAndFilterBar(searchController: _searchController),
              ),
            ],
          ),
        ),

        // 3. LISTE DES STATIONS (En bas, style "BottomSheet" fixe)
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(38),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Petite barre de saisie visuelle pour le style
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: StationsListWidget(
                    stations: nearestStations,
                    userLat: userLat,
                    userLng: userLng,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
