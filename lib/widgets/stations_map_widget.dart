import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/station.dart';
import '../config/app_colors.dart';
import '../services/google_maps_service.dart';

class StationsMapWidget extends StatefulWidget {
  final double userLat;
  final double userLng;
  final List<Station> stations;
  final void Function(Station station)? onStationTap;
  final bool enableBottomSheet;
  final bool showControls;
  final bool showLegend;
  final bool showCounter;

  const StationsMapWidget({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.stations,
    this.onStationTap,
    this.enableBottomSheet = true,
    this.showControls = true,
    this.showLegend = true,
    this.showCounter = true,
  });

  @override
  State<StationsMapWidget> createState() => _StationsMapWidgetState();
}

class _StationsMapWidgetState extends State<StationsMapWidget> {
  late final MapController _mapController;
  Station? _selectedStation;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Calcule la distance entre deux points (en km)
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const Distance distance = Distance();
    return distance.as(
      LengthUnit.Kilometer,
      LatLng(lat1, lon1),
      LatLng(lat2, lon2),
    );
  }

  /// Ouvre l'itinéraire dans Google Maps
  Future<void> _openDirections(Station station) async {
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
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(widget.userLat, widget.userLng),
            initialZoom: 13.0,
            minZoom: 5.0,
            maxZoom: 18.0,
            // Limiter la carte à la Guinée (approximatif)
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
            ),
          ),
          children: [
            // Couche OpenStreetMap
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.stations_service.app',
              tileProvider: NetworkTileProvider(),
              maxNativeZoom: 19,
              maxZoom: 19,
            ),

            // Marqueur Utilisateur (Position actuelle)
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(widget.userLat, widget.userLng),
                  width: 60,
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Cercle de précision
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(51),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.blue,
                            width: 2,
                          ),
                        ),
                      ),
                      // Icône utilisateur
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Marqueurs des Stations
            MarkerLayer(
              markers: widget.stations.map((station) {
                final distance = _calculateDistance(
                  widget.userLat,
                  widget.userLng,
                  station.lat,
                  station.lng,
                );

                // Couleur selon disponibilité
                Color statusColor = Colors.grey;
                if (station.isAvailable == true) {
                  statusColor = Colors.green;
                } else if (station.isAvailable == false) {
                  statusColor = Colors.red;
                }

                // Couleur selon la marque
                final brandColor =
                    AppColors.getBrandColor(station.brand ?? station.name);

                return Marker(
                  point: LatLng(station.lat, station.lng),
                  width: 60,
                  height: 60,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedStation = station;
                      });
                      if (widget.onStationTap != null) {
                        widget.onStationTap!(station);
                        return;
                      }
                      if (widget.enableBottomSheet) {
                        _showStationInfo(context, station, distance);
                      }
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Badge de disponibilité
                        Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(51),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: statusColor,
                              width: 3,
                            ),
                          ),
                        ),
                        // Badge de marque
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: brandColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_gas_station,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        // Indicateur de sélection
                        if (_selectedStation == station)
                          Positioned(
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: brandColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${distance.toStringAsFixed(1)} km',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        if (widget.showControls)
          Positioned(
            bottom: 20,
            right: 20,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  onPressed: () {
                    final currentZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currentZoom + 1,
                    );
                  },
                  backgroundColor: Colors.white,
                  elevation: 4,
                  child: const Icon(Icons.add, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  onPressed: () {
                    final currentZoom = _mapController.camera.zoom;
                    _mapController.move(
                      _mapController.camera.center,
                      currentZoom - 1,
                    );
                  },
                  backgroundColor: Colors.white,
                  elevation: 4,
                  child: const Icon(Icons.remove, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  heroTag: 'my_location',
                  onPressed: () {
                    _mapController.move(
                      LatLng(widget.userLat, widget.userLng),
                      14.0,
                    );
                    setState(() {
                      _selectedStation = null;
                    });
                  },
                  backgroundColor: Colors.white,
                  elevation: 4,
                  child:
                      const Icon(Icons.my_location, color: AppColors.primary),
                ),
              ],
            ),
          ),
        if (widget.showLegend)
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem(Colors.green, 'Disponible'),
                  const SizedBox(height: 4),
                  _buildLegendItem(Colors.red, 'Indisponible'),
                  const SizedBox(height: 4),
                  _buildLegendItem(Colors.grey, 'Inconnu'),
                ],
              ),
            ),
          ),
        if (widget.showCounter)
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(51),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_gas_station,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.stations.length} stations',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  void _showStationInfo(
      BuildContext context, Station station, double distance) {
    final brandColor = AppColors.getBrandColor(station.brand ?? station.name);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Poignée
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // En-tête
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: brandColor.withAlpha(26),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.local_gas_station,
                    color: brandColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${distance.toStringAsFixed(2)} km',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge de disponibilité
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: (station.isAvailable ?? false)
                        ? Colors.green.withAlpha(51)
                        : Colors.red.withAlpha(51),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: (station.isAvailable ?? false)
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  child: Text(
                    (station.isAvailable ?? false) ? 'Ouvert' : 'Fermé',
                    style: TextStyle(
                      color: (station.isAvailable ?? false)
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),

            // Informations
            _buildInfoRow(Icons.local_offer, 'Carburant', station.fuel),
            _buildInfoRow(Icons.access_time, 'Horaires', station.hours),
            if (station.brand != null)
              _buildInfoRow(Icons.business, 'Marque', station.brand!),

            const SizedBox(height: 20),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _openDirections(station);
                    },
                    icon: const Icon(Icons.directions),
                    label: const Text('Itinéraire'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brandColor,
                      side: BorderSide(color: brandColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        '/station-details',
                        arguments: station,
                      );
                    },
                    icon: const Icon(Icons.info_outline),
                    label: const Text('Détails'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
