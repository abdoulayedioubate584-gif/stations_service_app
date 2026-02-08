import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/firebase_service.dart';

class StationStatusScreen extends StatefulWidget {
  const StationStatusScreen({Key? key}) : super(key: key);

  @override
  State<StationStatusScreen> createState() => _StationStatusScreenState();
}

class _StationStatusScreenState extends State<StationStatusScreen> {
  bool _loading = true;
  bool _hasEssence = false;
  bool _hasGasoil = false;
  bool _hasGaz = false;
  String _stationName = "Chargement...";
  String? _stationId;

  bool get _isClosed => !(_hasEssence || _hasGasoil || _hasGaz);

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  /// Récupère l'identifiant de l'utilisateur actuel
  Future<String?> _getCurrentUserId() async {
    // Mode Firebase
    if (FirebaseAuthService.isConfigured()) {
      final user = FirebaseAuth.instance.currentUser;
      return user?.uid;
    }

    // Mode démo - utiliser l'email
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('demo_user_email');
      return email;
    } catch (e) {
      debugPrint('❌ Erreur récupération user ID: $e');
      return null;
    }
  }

  /// Charge le statut de la station depuis Firestore
  Future<void> _loadStatus() async {
    setState(() => _loading = true);

    try {
      final userId = await _getCurrentUserId();

      if (userId == null) {
        debugPrint('❌ Erreur : Aucun utilisateur connecté');
        if (mounted) {
          setState(() {
            _stationName = "Non connecté";
            _loading = false;
          });
        }
        return;
      }

      debugPrint('🔍 Recherche station pour user: $userId');

      // Mode Firebase
      if (FirebaseAuthService.isConfigured()) {
        final snapshot = await FirebaseFirestore.instance
            .collection('stations')
            .where('createdBy', isEqualTo: userId)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          final doc = snapshot.docs.first;
          final data = doc.data();

          final rawAvailableFuels = data['availableFuels'];
          Map<String, bool>? parsedAvailableFuels;
          if (rawAvailableFuels is Map) {
            parsedAvailableFuels = rawAvailableFuels.map(
              (k, v) => MapEntry(k.toString(), v == true),
            );
          }

          final bool baseAvailability =
              (data['isAvailable'] ?? data['hasFuel'] ?? false) as bool;
          final String fuelLabel = (data['fuel'] ?? '') as String;
          final String fuelLower = fuelLabel.toLowerCase();
          final bool mentionsEssence = fuelLower.contains('essence');
          final bool mentionsGasoil =
              fuelLower.contains('gasoil') || fuelLower.contains('gazole');
          final bool mentionsGaz = fuelLower.contains('gaz');

          final inferred = {
            'essence':
                baseAvailability && (mentionsEssence || fuelLower.isEmpty),
            'gasoil': baseAvailability &&
                (mentionsGasoil || (!mentionsEssence && !mentionsGaz)),
            'gaz': baseAvailability && mentionsGaz,
          };

          if (mounted) {
            setState(() {
              _stationId = doc.id;
              final fuels = parsedAvailableFuels ?? inferred;
              _hasEssence = fuels['essence'] == true;
              _hasGasoil = fuels['gasoil'] == true;
              _hasGaz = fuels['gaz'] == true;
              _stationName = data['name'] ?? "Ma Station";
            });
          }

          debugPrint(
              '✅ Station trouvée: $_stationName (Essence: $_hasEssence, Gasoil: $_hasGasoil, Gaz: $_hasGaz)');
        } else {
          if (mounted) {
            setState(() => _stationName = "Aucune station liée");
          }
          debugPrint('⚠️ Aucune station trouvée pour cet utilisateur');
        }
      }
      // Mode démo
      else {
        final prefs = await SharedPreferences.getInstance();
        final stationsRaw = prefs.getString('mock_stations') ?? '[]';
        final List<dynamic> stations = jsonDecode(stationsRaw) as List<dynamic>;

        final myStation = stations.cast<Map<String, dynamic>>().firstWhere(
              (s) => s['createdBy'] == userId,
              orElse: () => <String, dynamic>{},
            );

        Map<String, bool>? parsedAvailableFuels;
        final rawAvailableFuels = myStation['availableFuels'];
        if (rawAvailableFuels is Map) {
          parsedAvailableFuels = rawAvailableFuels.map(
            (k, v) => MapEntry(k.toString(), v == true),
          );
        }

        final bool baseAvailability = (myStation['isAvailable'] as bool?) ??
            (myStation['hasFuel'] as bool?) ??
            false;
        final String fuelLabel = (myStation['fuel'] as String?) ?? '';
        final String fuelLower = fuelLabel.toLowerCase();
        final bool mentionsEssence = fuelLower.contains('essence');
        final bool mentionsGasoil =
            fuelLower.contains('gasoil') || fuelLower.contains('gazole');
        final bool mentionsGaz = fuelLower.contains('gaz');
        final inferred = {
          'essence': baseAvailability && (mentionsEssence || fuelLower.isEmpty),
          'gasoil': baseAvailability &&
              (mentionsGasoil || (!mentionsEssence && !mentionsGaz)),
          'gaz': baseAvailability && mentionsGaz,
        };

        if (myStation.isNotEmpty && mounted) {
          setState(() {
            _stationId = myStation['id'] as String?;
            final fuels = parsedAvailableFuels ?? inferred;
            _hasEssence = fuels['essence'] == true;
            _hasGasoil = fuels['gasoil'] == true;
            _hasGaz = fuels['gaz'] == true;
            _stationName = myStation['name'] as String? ?? "Ma Station";
          });
        } else if (mounted) {
          setState(() => _stationName = "Aucune station liée");
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur lors du chargement : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de chargement: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _saveFuelStatus({
    required bool hasEssence,
    required bool hasGasoil,
    required bool hasGaz,
  }) async {
    if (_stationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Aucune station associée à votre compte'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        throw Exception('Utilisateur non connecté');
      }

      final fuels = {
        'essence': hasEssence,
        'gasoil': hasGasoil,
        'gaz': hasGaz,
      };
      final bool isAvailable = hasEssence || hasGasoil || hasGaz;

      // Mode Firebase
      if (FirebaseAuthService.isConfigured()) {
        await FirebaseFirestore.instance
            .collection('stations')
            .doc(_stationId)
            .update({
          'availableFuels': fuels,
          'isAvailable': isAvailable,
          // compat rétro
          'hasFuel': isAvailable,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        debugPrint(
            '✅ Carburants mis à jour dans Firebase: essence=$hasEssence, gasoil=$hasGasoil, gaz=$hasGaz');
      }
      // Mode démo
      else {
        final prefs = await SharedPreferences.getInstance();
        final stationsRaw = prefs.getString('mock_stations') ?? '[]';
        final List<dynamic> stations = jsonDecode(stationsRaw) as List<dynamic>;

        final index = stations
            .indexWhere((s) => (s as Map<String, dynamic>)['id'] == _stationId);

        if (index != -1) {
          final station = stations[index] as Map<String, dynamic>;
          station['availableFuels'] = fuels;
          station['isAvailable'] = isAvailable;
          // compat rétro: on garde aussi hasFuel si d'autres écrans l'utilisent encore
          station['hasFuel'] = isAvailable;
          station['updatedAt'] = DateTime.now().toIso8601String();
          await prefs.setString('mock_stations', jsonEncode(stations));

          debugPrint(
              '✅ Carburants mis à jour en mode démo: essence=$hasEssence, gasoil=$hasGasoil, gaz=$hasGaz');
        }
      }

      if (mounted) {
        setState(() {
          _hasEssence = hasEssence;
          _hasGasoil = hasGasoil;
          _hasGaz = hasGaz;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  isAvailable ? Icons.check_circle : Icons.block,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isAvailable
                        ? "Carburants mis à jour"
                        : "Station signalée : FERMÉE",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: isAvailable ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Erreur toggle: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = !_isClosed;
    final Color mainColor = isAvailable ? Colors.green : Colors.red;

    return Scaffold(
      backgroundColor: isAvailable ? Colors.green.shade50 : Colors.red.shade50,
      appBar: AppBar(
        title: const Text('Statut de ma Station'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatus,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _stationName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: mainColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(26),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                      border:
                          Border.all(color: mainColor.withAlpha(77), width: 2),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          isAvailable ? Icons.check_circle : Icons.cancel,
                          color: mainColor,
                          size: 60,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isAvailable ? 'STATION OUVERTE' : 'STATION FERMÉE',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: mainColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isAvailable
                              ? 'Sélectionnez les carburants disponibles'
                              : 'Aucun carburant disponible',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_stationId == null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(26),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info, color: Colors.orange),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Aucune station associée à votre compte. Contactez un administrateur.',
                              style: TextStyle(color: Colors.orange),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(26),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            value: _hasEssence,
                            title: const Text('Essence'),
                            onChanged: (v) => _saveFuelStatus(
                              hasEssence: v,
                              hasGasoil: _hasGasoil,
                              hasGaz: _hasGaz,
                            ),
                          ),
                          SwitchListTile(
                            value: _hasGasoil,
                            title: const Text('Gasoil'),
                            onChanged: (v) => _saveFuelStatus(
                              hasEssence: _hasEssence,
                              hasGasoil: v,
                              hasGaz: _hasGaz,
                            ),
                          ),
                          SwitchListTile(
                            value: _hasGaz,
                            title: const Text('Gaz'),
                            onChanged: (v) => _saveFuelStatus(
                              hasEssence: _hasEssence,
                              hasGasoil: _hasGasoil,
                              hasGaz: v,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () => _saveFuelStatus(
                          hasEssence: false,
                          hasGasoil: false,
                          hasGaz: false,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'SIGNALER STATION FERMÉE',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
