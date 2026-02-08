import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/firebase_stations_provider.dart';
import '../services/firebase_service.dart';

class StationProfileScreen extends ConsumerStatefulWidget {
  const StationProfileScreen({super.key});

  @override
  ConsumerState<StationProfileScreen> createState() => _StationProfileScreenState();
}

class _StationProfileScreenState extends ConsumerState<StationProfileScreen> {
  bool _loading = true;
  String? _stationId;

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _fuelController;
  late final TextEditingController _hoursController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _logoUrlController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _brandController = TextEditingController();
    _fuelController = TextEditingController();
    _hoursController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _descriptionController = TextEditingController();
    _logoUrlController = TextEditingController();
    _latController = TextEditingController();
    _lngController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _fuelController.dispose();
    _hoursController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _logoUrlController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<String?> _getCurrentUserId() async {
    if (FirebaseAuthService.isConfigured()) {
      return FirebaseAuth.instance.currentUser?.uid;
    }
    return FirebaseAuthService.getCurrentUserEmail();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    try {
      final userId = await _getCurrentUserId();
      if (userId == null) {
        throw Exception('Utilisateur non connecté');
      }

      if (FirebaseStationsService.isConfigured()) {
        final snapshot = await FirebaseFirestore.instance
            .collection('stations')
            .where('createdBy', isEqualTo: userId)
            .limit(1)
            .get();

        if (snapshot.docs.isEmpty) {
          throw Exception('Aucune station associée à ce compte');
        }

        final doc = snapshot.docs.first;
        final data = doc.data();
        _stationId = doc.id;

        _nameController.text = (data['name'] ?? '') as String;
        _brandController.text = (data['brand'] ?? '') as String;
        _fuelController.text = (data['fuel'] ?? '') as String;
        _hoursController.text = (data['hours'] ?? '') as String;
        _phoneController.text = (data['phone'] ?? '') as String;
        _addressController.text = (data['address'] ?? '') as String;
        _descriptionController.text = (data['description'] ?? '') as String;
        _logoUrlController.text = (data['logoUrl'] ?? '') as String;
        _latController.text = '${data['lat'] ?? ''}';
        _lngController.text = '${data['lng'] ?? ''}';
      } else {
        final prefs = await SharedPreferences.getInstance();
        final stationsRaw = prefs.getString('mock_stations') ?? '[]';
        final List<dynamic> stations = jsonDecode(stationsRaw) as List<dynamic>;

        final myStation = stations.cast<Map<String, dynamic>>().firstWhere(
              (s) => s['createdBy'] == userId,
              orElse: () => <String, dynamic>{},
            );

        if (myStation.isEmpty) {
          throw Exception('Aucune station associée à ce compte');
        }

        _stationId = myStation['id'] as String?;
        _nameController.text = (myStation['name'] ?? '') as String;
        _brandController.text = (myStation['brand'] ?? '') as String;
        _fuelController.text = (myStation['fuel'] ?? '') as String;
        _hoursController.text = (myStation['hours'] ?? '') as String;
        _phoneController.text = (myStation['phone'] ?? '') as String;
        _addressController.text = (myStation['address'] ?? '') as String;
        _descriptionController.text = (myStation['description'] ?? '') as String;
        _logoUrlController.text = (myStation['logoUrl'] ?? '') as String;
        _latController.text = '${myStation['lat'] ?? ''}';
        _lngController.text = '${myStation['lng'] ?? ''}';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur chargement profil station: $e'),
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

  Future<void> _save() async {
    if (_stationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune station associée à votre compte'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Coordonnées invalides (lat/lng).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final data = <String, dynamic>{
        'name': _nameController.text.trim(),
        'brand': _brandController.text.trim().isEmpty
            ? null
            : _brandController.text.trim(),
        'fuel': _fuelController.text.trim(),
        'hours': _hoursController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'description': _descriptionController.text.trim(),
        'logoUrl': _logoUrlController.text.trim(),
        'lat': lat,
        'lng': lng,
      };

      await ref.read(stationsCrudProvider.notifier).updateStation(_stationId!, data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil station mis à jour'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur sauvegarde: $e'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de ma station'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Field(label: 'Nom de la station', controller: _nameController),
                  _Field(label: 'Marque (optionnel)', controller: _brandController),
                  _Field(label: 'Carburants (ex: Essence, Diesel)', controller: _fuelController),
                  _Field(label: 'Horaires', controller: _hoursController),
                  _Field(label: 'Téléphone', controller: _phoneController),
                  _Field(label: 'Adresse', controller: _addressController),
                  _Field(
                    label: 'Description',
                    controller: _descriptionController,
                    maxLines: 3,
                  ),
                  _Field(label: 'Logo URL (optionnel)', controller: _logoUrlController),
                  Row(
                    children: [
                      Expanded(
                        child: _Field(
                          label: 'Latitude',
                          controller: _latController,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true, signed: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Field(
                          label: 'Longitude',
                          controller: _lngController,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true, signed: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _save,
                      icon: const Icon(Icons.save),
                      label: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType? keyboardType;

  const _Field({
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
