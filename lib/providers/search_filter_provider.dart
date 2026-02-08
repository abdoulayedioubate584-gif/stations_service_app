import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/station.dart';
import 'location_provider.dart';
import 'firebase_stations_provider.dart';

/// Provider pour la requête de recherche
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Provider pour le filtre de carburant
final fuelFilterProvider = StateProvider<String?>((ref) => null);

final brandFilterProvider = StateProvider<String?>((ref) => null);

final openOnlyProvider = StateProvider<bool>((ref) => false);

final maxDistanceKmProvider = StateProvider<double?>((ref) => null);

/// Provider combiné : stations statiques + Firestore
/// On retourne un AsyncValue pour que le .when() du HomeScreen fonctionne parfaitement
final filteredStationsProvider = Provider<AsyncValue<List<Station>>>((ref) {
  // 1. Source unique : stationsCrudProvider (démo ou Firebase)
  final stationsAsync = ref.watch(stationsCrudProvider);
  final locationState = ref.watch(locationProvider);

  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final fuelFilter = ref.watch(fuelFilterProvider)?.toLowerCase();
  final brandFilter = ref.watch(brandFilterProvider)?.toLowerCase();
  final openOnly = ref.watch(openOnlyProvider);
  final maxDistanceKm = ref.watch(maxDistanceKmProvider);

  if (stationsAsync is AsyncLoading) {
    return const AsyncLoading();
  }

  try {
    final allStations = stationsAsync.value ?? [];

    // 3. Filtrage
    final filtered = allStations.where((station) {
      final matchesSearch = searchQuery.isEmpty ||
          station.name.toLowerCase().contains(searchQuery) ||
          station.fuel.toLowerCase().contains(searchQuery);

      final matchesFuel = fuelFilter == null ||
          fuelFilter.isEmpty ||
          station.fuel.toLowerCase().contains(fuelFilter);

      final matchesBrand = brandFilter == null ||
          brandFilter.isEmpty ||
          (station.brand ?? '').toLowerCase().contains(brandFilter);

      final matchesOpen = !openOnly || !station.isClosed;

      bool matchesDistance = true;
      if (maxDistanceKm != null && maxDistanceKm > 0) {
        final pos = locationState.position;
        if (pos == null) {
          matchesDistance = true;
        } else {
          final meters = Geolocator.distanceBetween(
            pos.latitude,
            pos.longitude,
            station.lat,
            station.lng,
          );
          matchesDistance = meters <= (maxDistanceKm * 1000);
        }
      }

      return matchesSearch &&
          matchesFuel &&
          matchesBrand &&
          matchesOpen &&
          matchesDistance;
    }).toList();

    return AsyncData(filtered);
  } catch (e, stack) {
    return AsyncError(e, stack);
  }
});
