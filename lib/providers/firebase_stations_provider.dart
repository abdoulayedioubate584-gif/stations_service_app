import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/station.dart';
import '../services/firebase_service.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Source de vérité des stations.
// En prod (Firebase configuré): lit/écrit sur Firestore.
// En démo: lit/écrit sur SharedPreferences (mock_stations).

final firebaseStationsProvider = StreamProvider<List<Station>>((ref) {
  return FirebaseFirestore.instance
      .collection('stations')
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => Station.fromFirestore(doc)).toList();
  });
});

class StationsCrudNotifier extends AsyncNotifier<List<Station>> {
  // Sécurité de base: on refuse les coordonnées incohérentes.
  bool _isValidStation(Station s) {
    if (s.lat.isNaN || s.lng.isNaN) return false;
    if (s.lat < -90 || s.lat > 90) return false;
    if (s.lng < -180 || s.lng > 180) return false;
    return true;
  }

  // Persistance locale (mode démo): sauvegarde la liste nettoyée.
  Future<void> _persistDemoStations(List<Station> stations) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = stations.map((s) => s.toJson()).toList();
    await prefs.setString('mock_stations', jsonEncode(payload));
  }

  // Chargement: récupère les stations depuis la bonne source (Firebase/démo)
  // + normalise les champs (compatibilité hasFuel -> isAvailable)
  // + nettoie les entrées invalides (lat/lng).
  Future<List<Station>> _load() async {
    // MODE FIREBASE
    if (FirebaseStationsService.isConfigured()) {
      final snapshot =
          await FirebaseFirestore.instance.collection('stations').get();
      final list =
          snapshot.docs.map((doc) => Station.fromFirestore(doc)).toList();
      // On filtre les entrées invalides (suppression Firestore non automatique ici)
      return list.where(_isValidStation).toList();
    }

    // MODE DÉMO
    final rawList = await FirebaseStationsService.getStations();
    final parsed = <Station>[];

    for (final item in rawList) {
      try {
        final normalized = Map<String, dynamic>.from(item);
        if (normalized.containsKey('hasFuel') &&
            !normalized.containsKey('isAvailable')) {
          normalized['isAvailable'] = normalized['hasFuel'];
        }
        parsed.add(Station.fromJson(normalized));
      } catch (_) {
        // Skip invalid json
      }
    }

    final cleaned = parsed.where(_isValidStation).toList();
    if (cleaned.length != parsed.length) {
      await _persistDemoStations(cleaned);
    }
    return cleaned;
  }

  @override
  Future<List<Station>> build() async {
    // Appelé automatiquement par Riverpod au premier watch.
    return _load();
  }

  // Force le rechargement après une mutation (add/update/delete)
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  // Ajout d'une station (admin)
  Future<void> addStation(Map<String, dynamic> stationData) async {
    if (FirebaseStationsService.isConfigured()) {
      final data = Map<String, dynamic>.from(stationData);
      // Normalisation: si l'ancien champ hasFuel existe, on le convertit
      if (data.containsKey('hasFuel') && !data.containsKey('isAvailable')) {
        data['isAvailable'] = data['hasFuel'];
      }
      data.putIfAbsent('createdAt', () => FieldValue.serverTimestamp());
      await FirebaseFirestore.instance.collection('stations').add(data);
    } else {
      await FirebaseStationsService.addStation(stationData);
    }
    await refresh();
  }

  // Mise à jour d'une station (admin / station propriétaire)
  Future<void> updateStation(String id, Map<String, dynamic> data) async {
    if (FirebaseStationsService.isConfigured()) {
      await FirebaseFirestore.instance
          .collection('stations')
          .doc(id)
          .update(data);
    } else {
      await FirebaseStationsService.updateStation(id, data);
    }
    await refresh();
  }

  // Suppression d'une station (admin)
  Future<void> deleteStation(String id) async {
    if (FirebaseStationsService.isConfigured()) {
      await FirebaseFirestore.instance.collection('stations').doc(id).delete();
    } else {
      await FirebaseStationsService.deleteStation(id);
    }
    await refresh();
  }
}

final stationsCrudProvider =
    AsyncNotifierProvider<StationsCrudNotifier, List<Station>>(
  StationsCrudNotifier.new,
);
