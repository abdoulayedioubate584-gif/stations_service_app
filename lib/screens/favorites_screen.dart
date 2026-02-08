import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/station.dart';
import '../providers/search_filter_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/stations_list_widget.dart';
import '../config/app_colors.dart';

/// Écran affichant les stations favorites
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesNotifierProvider);
    final stationsAsync = ref.watch(filteredStationsProvider); // 👈 AsyncValue

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Stations Favorites"),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(favoritesNotifierProvider.notifier).refresh(),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: favoritesAsync.when(
        data: (favoriteNames) {
          if (favoriteNames.isEmpty) {
            return _buildEmptyState(context);
          }

          // On combine avec stationsAsync
          return stationsAsync.when(
            data: (allStations) {
              // Filtrer les stations favorites
              final favoriteStations = allStations
                  .where((station) => favoriteNames.contains(station.name))
                  .toList();

              if (favoriteStations.isEmpty) {
                return _buildEmptyState(context);
              }

              return Column(
                children: [
                  // Résumé
                  _buildSummaryCard(favoriteStations),
                  // Liste des favoris
                  Expanded(
                    child: StationsListWidget(stations: favoriteStations),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, st) => Center(
              child: Text("Erreur lors du chargement des stations: $error"),
            ),
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("Chargement de vos favoris..."),
            ],
          ),
        ),
        error: (error, st) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text("Erreur lors du chargement des favoris"),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(favoritesNotifierProvider),
                child: const Text("Réessayer"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            "Aucune station favorite",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Ajoutez des stations à vos favoris\npour les retrouver facilement ici",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Retour à la carte
              Navigator.pop(context);
            },
            icon: const Icon(Icons.explore),
            label: const Text("Explorer les stations"),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(List<Station> stations) {
    // Compter les types de carburant
    final fuelSet = <String>{};
    for (final station in stations) {
      final fuels = station.fuel.split(',');
      for (final fuel in fuels) {
        fuelSet.add(fuel.trim());
      }
    }

    // Compter les marques
    final brands = <String>{};
    for (final station in stations) {
      final brand = (station.brand ?? '').trim(); // sécurise et nettoie
      if (brand.isNotEmpty) {
        brands.add(brand.toUpperCase());
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Résumé de vos favoris",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    icon: Icons.local_gas_station,
                    label: "Stations",
                    value: "${stations.length}",
                    color: AppColors.error,
                  ),
                  _buildStatItem(
                    icon: Icons.local_offer,
                    label: "Carburants",
                    value: "${fuelSet.length}",
                    color: AppColors.warning,
                  ),
                  _buildStatItem(
                    icon: Icons.business,
                    label: "Marques",
                    value: "${brands.length}",
                    color: AppColors.info,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
