import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

import 'trip_history_service.dart';
import '../models/trip_history_entry.dart';

/// Service pour gérer les interactions avec Google Maps
class GoogleMapsService {
  /// Lance les directions vers une station dans Google Maps
  static Future<bool> openDirections({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    try {
      // Construire l'URL correctement
      final String destination = "$latitude,$longitude";
      final String baseUrl = "https://www.google.com/maps/search/$destination";

      final Uri url = Uri.parse(baseUrl);

      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      }

      return false;
    } catch (e) {
      print("Erreur lors du lancement de Google Maps: $e");
      return false;
    }
  }

  /// Alterne: Lancer l'app Google Maps pour les directions
  static Future<bool> openDirectionsWithApp({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    try {
      // Format pour l'app Google Maps
      final Uri url = Uri(
        scheme: 'https',
        host: 'maps.app.goo.gl',
        path: '/maps/dir/',
        queryParameters: {
          'api': '1',
          'destination': '$latitude,$longitude',
        },
      );

      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      }

      return false;
    } catch (e) {
      print("Erreur lors du lancement de Google Maps: $e");
      return false;
    }
  }

  static Future<Position?> _getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  /// Directions Google Maps en partant de la position actuelle (GPS)
  static Future<bool> openDirectionsFromCurrentLocation({
    required double destinationLat,
    required double destinationLng,
    String? stationId,
    String? stationName,
  }) async {
    try {
      final pos = await _getCurrentPosition();
      final destination = '$destinationLat,$destinationLng';

      await TripHistoryService.add(
        TripHistoryEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          stationId: stationId,
          stationName: stationName ?? 'Station',
          destinationLat: destinationLat,
          destinationLng: destinationLng,
          originLat: pos?.latitude,
          originLng: pos?.longitude,
          createdAt: DateTime.now(),
        ),
      );

      // Si la position n'est pas dispo, fallback: ouvrir la destination quand même.
      if (pos == null) {
        final url = Uri.parse(
            'https://www.google.com/maps/dir/?api=1&destination=$destination');
        if (await canLaunchUrl(url)) {
          return await launchUrl(url, mode: LaunchMode.externalApplication);
        }
        return false;
      }

      final origin = '${pos.latitude},${pos.longitude}';
      final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destination&travelmode=driving',
      );
      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      }

      return false;
    } catch (e) {
      print("Erreur lors du lancement de Google Maps (GPS): $e");
      return false;
    }
  }
}
