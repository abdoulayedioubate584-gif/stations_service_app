import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/station.dart';
import '../config/app_colors.dart';
import '../providers/location_provider.dart';
import '../services/google_maps_service.dart';

class StationsListWidget extends ConsumerWidget {
  final List<Station> stations;
  final double? userLat;
  final double? userLng;

  const StationsListWidget({
    super.key,
    required this.stations,
    this.userLat,
    this.userLng,
  });

  Future<void> _ouvrirItineraire(BuildContext context, Station station) async {
    final ok = await GoogleMapsService.openDirectionsFromCurrentLocation(
      destinationLat: station.lat,
      destinationLng: station.lng,
      stationId: station.id,
      stationName: station.name,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir l\'itinéraire')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationState = ref.watch(locationProvider);
    final userPos = locationState.position;

    // --- 1. TRI PAR DISTANCE ---
    List<Station> sortedStations = List.from(stations);
    if (userPos != null) {
      sortedStations.sort((a, b) {
        double distA = Geolocator.distanceBetween(
            userPos.latitude, userPos.longitude, a.lat, a.lng);
        double distB = Geolocator.distanceBetween(
            userPos.latitude, userPos.longitude, b.lat, b.lng);
        return distA.compareTo(distB);
      });
    }

    if (sortedStations.isEmpty) {
      return const Center(
        child: Text("Aucune station trouvée",
            style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: sortedStations.length,
      itemBuilder: (context, index) {
        final station = sortedStations[index];
        final brandColor = AppColors.getBrandColor(station.name);

        // --- 2. CALCUL DE LA DISTANCE ---
        String distanceLabel = "-- km";
        if (userPos != null) {
          double distanceInMeters = Geolocator.distanceBetween(
              userPos.latitude, userPos.longitude, station.lat, station.lng);

          distanceLabel = distanceInMeters >= 1000
              ? "${(distanceInMeters / 1000).toStringAsFixed(1)} km"
              : "${distanceInMeters.round()} m";
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.pushNamed(context, '/station-details',
                arguments: station),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  // Logo / Icône avec couleur de la marque
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: brandColor.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.local_gas_station,
                        color: brandColor, size: 28),
                  ),
                  const SizedBox(width: 12),

                  // Informations
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                station.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              distanceLabel,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "🕒 ${station.hours}",
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildFuelChips(station),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "⛽ ${station.fuel}",
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // --- BOUTON ITINÉRAIRE ---
                  const VerticalDivider(),
                  IconButton(
                    icon: const Icon(Icons.directions,
                        color: AppColors.primary, size: 30),
                    onPressed: () => _ouvrirItineraire(context, station),
                    tooltip: "Y aller",
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _chip(String text, {required Color bg, required Color fg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFuelChips(Station station) {
    final fuels = station.availableFuels;
    if (fuels == null) {
      final bool isAvailable = station.isAvailable ?? false;
      return _chip(
        isAvailable ? 'DISPONIBLE' : 'INDISPONIBLE',
        bg: isAvailable
            ? AppColors.success.withAlpha(38)
            : AppColors.error.withAlpha(38),
        fg: isAvailable ? AppColors.success : AppColors.error,
      );
    }

    final hasAny = fuels.values.any((v) => v == true);
    if (!hasAny) {
      return _chip(
        'FERMÉE',
        bg: AppColors.error.withAlpha(38),
        fg: AppColors.error,
      );
    }

    final widgets = <Widget>[];
    if (fuels['essence'] == true) {
      widgets.add(
        _chip(
          'Essence',
          bg: AppColors.success.withAlpha(38),
          fg: AppColors.success,
        ),
      );
    }
    if (fuels['gasoil'] == true) {
      widgets.add(
        _chip(
          'Gasoil',
          bg: AppColors.success.withAlpha(38),
          fg: AppColors.success,
        ),
      );
    }
    if (fuels['gaz'] == true) {
      widgets.add(
        _chip(
          'Gaz',
          bg: AppColors.success.withAlpha(38),
          fg: AppColors.success,
        ),
      );
    }

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: widgets,
    );
  }
}
