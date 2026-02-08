import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_colors.dart';
import '../providers/trip_history_provider.dart';
import '../services/google_maps_service.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(tripHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text(
          'Historique des trajets',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Vider',
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Vider l\'historique'),
                  content: const Text(
                      'Voulez-vous vraiment supprimer tout l\'historique ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Vider'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(tripHistoryProvider.notifier).clear();
              }
            },
          ),
        ],
      ),
      body: historyAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 72, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text(
                    'Aucun trajet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vos itinéraires apparaîtront ici.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              final dateStr =
                  '${e.createdAt.day.toString().padLeft(2, '0')}/'
                  '${e.createdAt.month.toString().padLeft(2, '0')}/'
                  '${e.createdAt.year} '
                  '${e.createdAt.hour.toString().padLeft(2, '0')}:'
                  '${e.createdAt.minute.toString().padLeft(2, '0')}';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.withAlpha(38)),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1A00A651),
                    child: Icon(Icons.route, color: AppColors.primary),
                  ),
                  title: Text(
                    e.stationName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(dateStr),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Ouvrir',
                        icon: const Icon(Icons.directions, color: Colors.blue),
                        onPressed: () async {
                          final ok = await GoogleMapsService
                              .openDirectionsFromCurrentLocation(
                            destinationLat: e.destinationLat,
                            destinationLng: e.destinationLng,
                          );
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Impossible d\'ouvrir l\'itinéraire'),
                              ),
                            );
                          }
                        },
                      ),
                      IconButton(
                        tooltip: 'Supprimer',
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await ref
                              .read(tripHistoryProvider.notifier)
                              .removeById(e.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Erreur: $e'),
          ),
        ),
      ),
    );
  }
}
