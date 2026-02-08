import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../models/station.dart';
import '../providers/location_provider.dart';
import '../providers/user_role_provider.dart';
import '../providers/search_filter_provider.dart';
import '../providers/view_mode_provider.dart';
import '../providers/firebase_stations_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/stations_map_widget.dart';
import '../widgets/stations_list_widget.dart';
import '../widgets/app_drawer.dart';
import '../config/app_colors.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;

  Future<void> _openFiltersSheet(BuildContext context, List<Station> stations) {
    final brands = <String>{};
    for (final s in stations) {
      final b = (s.brand ?? '').trim();
      if (b.isNotEmpty) brands.add(b);
    }
    final brandOptions = brands.toList()..sort();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Consumer(
              builder: (context, ref, _) {
                final fuel = ref.watch(fuelFilterProvider);
                final brand = ref.watch(brandFilterProvider);
                final openOnly = ref.watch(openOnlyProvider);
                final maxKm = ref.watch(maxDistanceKmProvider) ?? 0;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filtres',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue:
                          (fuel == null || fuel.isEmpty) ? null : fuel,
                      decoration: const InputDecoration(
                        labelText: 'Carburant',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'essence', child: Text('Essence')),
                        DropdownMenuItem(
                            value: 'gasoil', child: Text('Gasoil')),
                        DropdownMenuItem(value: 'gaz', child: Text('Gaz')),
                      ],
                      onChanged: (v) =>
                          ref.read(fuelFilterProvider.notifier).state = v,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue:
                          (brand == null || brand.isEmpty) ? null : brand,
                      decoration: const InputDecoration(
                        labelText: 'Marque',
                        border: OutlineInputBorder(),
                      ),
                      items: brandOptions
                          .map(
                            (b) => DropdownMenuItem(
                              value: b,
                              child: Text(b),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          ref.read(brandFilterProvider.notifier).state = v,
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: openOnly,
                      onChanged: (v) =>
                          ref.read(openOnlyProvider.notifier).state = v,
                      title: const Text('Stations ouvertes seulement'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      maxKm <= 0
                          ? 'Distance: aucune'
                          : 'Distance: ${maxKm.toStringAsFixed(0)} km',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      min: 0,
                      max: 30,
                      divisions: 30,
                      value: maxKm.clamp(0, 30),
                      onChanged: (v) => ref
                          .read(maxDistanceKmProvider.notifier)
                          .state = v <= 0 ? null : v,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              ref.read(fuelFilterProvider.notifier).state =
                                  null;
                              ref.read(brandFilterProvider.notifier).state =
                                  null;
                              ref.read(openOnlyProvider.notifier).state = false;
                              ref.read(maxDistanceKmProvider.notifier).state =
                                  null;
                              Navigator.pop(context);
                            },
                            child: const Text('Réinitialiser'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Appliquer'),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _searchAndFiltersBar(BuildContext context, List<Station> stations) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Rechercher une station...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withAlpha(38)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withAlpha(38)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 48,
            width: 48,
            child: OutlinedButton(
              onPressed: () => _openFiltersSheet(context, stations),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Icon(Icons.tune),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fuelChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(26),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  List<Widget> _buildFuelChips(Station station) {
    final fuels = station.availableFuels;
    if (fuels != null) {
      final chips = <Widget>[];
      if (fuels['essence'] == true) chips.add(_fuelChip('Essence'));
      if (fuels['gasoil'] == true) chips.add(_fuelChip('Diesel'));
      if (fuels['gaz'] == true) chips.add(_fuelChip('Gaz'));
      if (chips.isNotEmpty) return chips;
      return [_fuelChip('Fermée')];
    }

    final lower = station.fuel.toLowerCase();
    final chips = <Widget>[];
    if (lower.contains('essence')) chips.add(_fuelChip('Essence'));
    if (lower.contains('diesel') ||
        lower.contains('gasoil') ||
        lower.contains('gazole')) {
      chips.add(_fuelChip('Diesel'));
    }
    if (lower.contains('gaz') || lower.contains('gpl'))
      chips.add(_fuelChip('Gaz'));
    if (chips.isEmpty) chips.add(_fuelChip('Carburant'));
    return chips;
  }

  Widget _stationCard(BuildContext context, Station station) {
    final brand = (station.brand?.trim().isNotEmpty ?? false)
        ? station.brand!
        : 'Station';

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/station-details',
        arguments: station,
      ),
      child: Container(
        width: 260,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withAlpha(38)),
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.grey.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.local_gas_station, color: Colors.grey),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          station.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Consumer(
                        builder: (context, ref, _) {
                          final favsAsync =
                              ref.watch(favoritesNotifierProvider);
                          final favs = favsAsync.value ?? const <String>[];
                          final isFav = favs.contains(station.name);
                          return IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.grey,
                              size: 18,
                            ),
                            onPressed: () => ref
                                .read(favoritesNotifierProvider.notifier)
                                .toggleFavorite(station.name),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    brand,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _buildFuelChips(station),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(userRoleProvider);
      ref.invalidate(isAdminProvider);
      ref.invalidate(isStationProvider);
      ref.invalidate(isUserProvider);

      // Important en mode démo: les stations peuvent être modifiées via SharedPreferences
      // (ex: station signale fermée), donc on force un reload à l'entrée du Home.
      ref.invalidate(stationsCrudProvider);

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
    final isMapView = ref.watch(isMapViewProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stations Guinée',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 2),
            Text(
              'Conakry',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'Menu',
            ),
          ),
        ],
      ),
      body: stationsAsync.when(
        data: (stationsList) {
          final userPos = locationState.position;
          final List<Station> nearestStations;
          if (userPos == null) {
            final sorted = List<Station>.from(stationsList);
            sorted.sort((a, b) {
              final openA = !a.isClosed;
              final openB = !b.isClosed;
              if (openA != openB) {
                return openB ? 1 : -1;
              }
              return a.name.compareTo(b.name);
            });
            nearestStations = sorted;
          } else {
            final sorted = List<Station>.from(stationsList);
            sorted.sort((a, b) {
              final openA = !a.isClosed;
              final openB = !b.isClosed;
              if (openA != openB) {
                return openB ? 1 : -1;
              }

              final distA = Geolocator.distanceBetween(
                  userPos.latitude, userPos.longitude, a.lat, a.lng);
              final distB = Geolocator.distanceBetween(
                  userPos.latitude, userPos.longitude, b.lat, b.lng);
              return distA.compareTo(distB);
            });
            nearestStations = sorted;
          }

          if (!isMapView) {
            return SafeArea(
              child: Column(
                children: [
                  _searchAndFiltersBar(context, stationsList),
                  Expanded(
                    child: StationsListWidget(
                      stations: nearestStations,
                      userLat: locationState.position?.latitude,
                      userLng: locationState.position?.longitude,
                    ),
                  ),
                ],
              ),
            );
          }

          final panelStations = nearestStations.take(10).toList();

          return Stack(
            children: [
              StationsMapWidget(
                userLat: locationState.position?.latitude ?? 9.509,
                userLng: locationState.position?.longitude ?? -13.712,
                stations: nearestStations,
                onStationTap: (station) => Navigator.pushNamed(
                  context,
                  '/station-details',
                  arguments: station,
                ),
                enableBottomSheet: false,
                showControls: false,
                showLegend: false,
                showCounter: false,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: SafeArea(
                  child: _searchAndFiltersBar(context, stationsList),
                ),
              ),
              Positioned(
                right: 18,
                top: 120,
                child: FloatingActionButton(
                  heroTag: 'favorites',
                  backgroundColor: Colors.red,
                  onPressed: () => Navigator.pushNamed(context, '/favorites'),
                  child: const Icon(Icons.favorite, color: Colors.white),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(26),
                        blurRadius: 16,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text(
                            'Stations près de vous',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 98,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: panelStations.length,
                          itemBuilder: (context, i) =>
                              _stationCard(context, panelStations[i]),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (err, stack) => Center(
          child: Text("Erreur de chargement : $err"),
        ),
      ),
    );
  }
}
