import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/station.dart';
import '../config/app_colors.dart';
import '../providers/favorites_provider.dart';
import '../providers/fuel_report_provider.dart';
import '../services/fuel_report_service.dart';
import '../models/fuel_report_entry.dart';
import '../services/google_maps_service.dart';

class StationDetailsScreen extends ConsumerStatefulWidget {
  final Station station;

  const StationDetailsScreen({super.key, required this.station});

  @override
  ConsumerState<StationDetailsScreen> createState() =>
      _StationDetailsScreenState();
}

class _StationDetailsScreenState extends ConsumerState<StationDetailsScreen> {
  Future<void> _openDirections(Station station) async {
    try {
      final ok = await GoogleMapsService.openDirectionsFromCurrentLocation(
        destinationLat: station.lat,
        destinationLng: station.lng,
        stationId: station.id,
        stationName: station.name,
      );
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir l\'itinéraire')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ouvrir la carte: $e')),
        );
      }
    }
  }

  String _prettyFuel(String fuelType) {
    switch (fuelType) {
      case 'essence':
        return 'Essence';
      case 'gasoil':
        return 'Gasoil';
      case 'gaz':
        return 'Gaz';
      default:
        return fuelType;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'à l\'instant';
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours} h';
    return 'il y a ${diff.inDays} j';
  }

  Future<void> _submitFuelReport({
    required Station station,
    required String fuelType,
    required bool available,
  }) async {
    final stationId = station.id ?? station.name;
    await FuelReportService.add(
      FuelReportEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        stationId: stationId,
        stationName: station.name,
        fuelType: fuelType,
        available: available,
        createdAt: DateTime.now(),
      ),
    );
    ref.invalidate(latestFuelReportsForStationProvider(stationId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          available
              ? '✅ ${_prettyFuel(fuelType)} disponible signalé'
              : '⛔ Rupture ${_prettyFuel(fuelType)} signalée',
        ),
      ),
    );
  }

  Future<void> _openReportSheet(Station station) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Signaler un carburant',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _fuelReportRow(station, 'essence'),
                const SizedBox(height: 10),
                _fuelReportRow(station, 'gasoil'),
                const SizedBox(height: 10),
                _fuelReportRow(station, 'gaz'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _fuelReportRow(Station station, String fuelType) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _prettyFuel(fuelType),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        OutlinedButton(
          onPressed: () async {
            Navigator.pop(context);
            await _submitFuelReport(
              station: station,
              fuelType: fuelType,
              available: true,
            );
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.green,
          ),
          child: const Text('OK'),
        ),
        const SizedBox(width: 10),
        OutlinedButton(
          onPressed: () async {
            Navigator.pop(context);
            await _submitFuelReport(
              station: station,
              fuelType: fuelType,
              available: false,
            );
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
          ),
          child: const Text('Rupture'),
        ),
      ],
    );
  }

  Future<void> _callStation(String phone) async {
    final normalized = phone.replaceAll(' ', '');
    final uri = Uri(scheme: 'tel', path: normalized);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Impossible de lancer l\'appel.')),
    );
  }

  Future<void> _whatsappStation(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final url = Uri.parse('https://wa.me/$digits');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Impossible d\'ouvrir WhatsApp.')),
    );
  }

  Future<void> _shareStationLocation(Station station) async {
    final link =
        'https://www.google.com/maps/search/?api=1&query=${station.lat},${station.lng}';
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lien copié dans le presse-papiers.')),
    );
  }

  Widget _buildFuelBadges(Station station) {
    final fuels = station.availableFuels;
    if (fuels == null) {
      final bool isAvailable = station.isAvailable ?? false;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isAvailable
              ? Colors.green.withAlpha(26)
              : Colors.red.withAlpha(26),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          isAvailable ? 'DISPONIBLE' : 'INDISPONIBLE',
          style: TextStyle(
            color: isAvailable ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final bool hasAny = fuels.values.any((v) => v == true);
    if (!hasAny) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.withAlpha(26),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'STATION FERMÉE',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    final labels = <String>[];
    if (fuels['essence'] == true) labels.add('Essence');
    if (fuels['gasoil'] == true) labels.add('Gasoil');
    if (fuels['gaz'] == true) labels.add('Gaz');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: labels
          .map(
            (label) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withAlpha(38)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // On récupère la couleur proprement
    final Color colorBrand = AppColors.getBrandColor(widget.station.name);
    final station = widget.station;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    Container(
                      height: 220,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorBrand,
                            colorBrand.withAlpha(179),
                          ],
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                station.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (station.brand?.trim().isNotEmpty ?? false)
                                    ? station.brand!
                                    : 'Station',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      right: 8,
                      child: Consumer(
                        builder: (context, ref, _) {
                          final favsAsync =
                              ref.watch(favoritesNotifierProvider);
                          final favs = favsAsync.value ?? const <String>[];
                          final isFav = favs.contains(station.name);
                          return CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.black87,
                              ),
                              onPressed: () => ref
                                  .read(favoritesNotifierProvider.notifier)
                                  .toggleFavorite(station.name),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _sectionCard(
                        icon: Icons.local_gas_station,
                        iconColor: AppColors.primary,
                        title: 'Carburants disponibles',
                        child: _buildFuelBadges(station),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.campaign,
                        iconColor: Colors.deepPurple,
                        title: 'Signalements utilisateurs',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Consumer(
                              builder: (context, ref, _) {
                                final stationId = station.id ?? station.name;
                                final reportsAsync = ref.watch(
                                  latestFuelReportsForStationProvider(
                                      stationId),
                                );
                                return reportsAsync.when(
                                  data: (reports) {
                                    if (reports.isEmpty) {
                                      return Text(
                                        'Aucun signalement récent.',
                                        style:
                                            TextStyle(color: Colors.grey[700]),
                                      );
                                    }

                                    final items = <Widget>[];
                                    for (final t in [
                                      'essence',
                                      'gasoil',
                                      'gaz'
                                    ]) {
                                      final r = reports[t];
                                      if (r == null) continue;
                                      items.add(
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 8),
                                          child: Row(
                                            children: [
                                              Icon(
                                                r.available
                                                    ? Icons.check_circle
                                                    : Icons.cancel,
                                                color: r.available
                                                    ? Colors.green
                                                    : Colors.red,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  '${_prettyFuel(r.fuelType)}: ${r.available ? 'Disponible' : 'Rupture'}',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600),
                                                ),
                                              ),
                                              Text(
                                                _timeAgo(r.createdAt),
                                                style: TextStyle(
                                                    color: Colors.grey[600],
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }
                                    if (items.isEmpty) {
                                      return Text(
                                        'Aucun signalement récent.',
                                        style:
                                            TextStyle(color: Colors.grey[700]),
                                      );
                                    }
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: items,
                                    );
                                  },
                                  loading: () => const SizedBox(
                                    height: 36,
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    ),
                                  ),
                                  error: (e, _) => Text('Erreur: $e'),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _openReportSheet(station),
                                icon: const Icon(Icons.add),
                                label: const Text('Faire un signalement'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.access_time,
                        iconColor: Colors.blue,
                        title: "Horaires d'ouverture",
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              station.hours,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.grey.withAlpha(26),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                station.isClosed
                                    ? 'Fermée'
                                    : 'Ouvert maintenant',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.handyman,
                        iconColor: Colors.orange,
                        title: 'Services disponibles',
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withAlpha(26),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.circle,
                                            size: 10, color: Colors.green),
                                        SizedBox(width: 10),
                                        Text('Lavage'),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withAlpha(26),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.circle,
                                            size: 10, color: Colors.green),
                                        SizedBox(width: 10),
                                        Text('Boutique'),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.withAlpha(26),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.circle,
                                      size: 10, color: Colors.green),
                                  SizedBox(width: 10),
                                  Text('Gonflage'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.location_on,
                        iconColor: Colors.red,
                        title: 'Localisation',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lat: ${station.lat.toStringAsFixed(5)}',
                              style: const TextStyle(color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lng: ${station.lng.toStringAsFixed(5)}',
                              style: const TextStyle(color: Colors.black87),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _openDirections(station),
                                icon: const Icon(Icons.near_me),
                                label: const Text("Obtenir l'itinéraire"),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.star,
                        iconColor: Colors.amber,
                        title: 'Avis des utilisateurs',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber),
                                const Icon(Icons.star, color: Colors.amber),
                                const Icon(Icons.star, color: Colors.amber),
                                const Icon(Icons.star, color: Colors.amber),
                                const Icon(Icons.star_half,
                                    color: Colors.amber),
                                const SizedBox(width: 8),
                                Text(
                                  '(4.8 / 5.0)',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '125 avis - Excellente station avec un bon service',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionCard(
                        icon: Icons.call,
                        iconColor: Colors.green,
                        title: 'Contact',
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: (station.phone ?? '')
                                            .trim()
                                            .isEmpty
                                        ? null
                                        : () => _callStation(station.phone!),
                                    icon: const Icon(Icons.phone),
                                    label: const Text('Appeler'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: (station.phone ?? '')
                                            .trim()
                                            .isEmpty
                                        ? null
                                        : () =>
                                            _whatsappStation(station.phone!),
                                    icon: const Icon(Icons.chat),
                                    label: const Text('WhatsApp'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _shareStationLocation(station),
                                icon: const Icon(Icons.share),
                                label: const Text('Partager la localisation'),
                              ),
                            ),
                            if ((station.phone ?? '').trim().isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Numéro indisponible pour cette station.',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Retour à la carte',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
