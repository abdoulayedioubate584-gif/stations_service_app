import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_colors.dart'; // Pour garder ton style visuel
import '../providers/firebase_stations_provider.dart';

class AddStationScreen extends ConsumerStatefulWidget {
  const AddStationScreen({super.key});

  @override
  ConsumerState<AddStationScreen> createState() => _AddStationScreenState();
}

class _AddStationScreenState extends ConsumerState<AddStationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _fuelTypesController =
      TextEditingController(); // Liste des types (Essence, Diesel)
  final _hoursController = TextEditingController();
  final _brandController = TextEditingController();
  final _phoneController = TextEditingController();
  final _managerUidController =
      TextEditingController(); // 👈 IMPORTANT pour lier un gérant

  bool _isSaving = false;

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ Permission localisation refusée")),
        );
      }
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    setState(() {
      _latController.text = position.latitude.toString();
      _lngController.text = position.longitude.toString();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Position GPS récupérée")),
      );
    }
  }

  Future<void> _addStation() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final stationData = {
          'name': _nameController.text.trim(),
          'lat': double.tryParse(_latController.text) ?? 0.0,
          'lng': double.tryParse(_lngController.text) ?? 0.0,
          'fuel': _fuelTypesController.text.trim(),
          'hours': _hoursController.text.trim(),
          'brand': _brandController.text.trim().isEmpty
              ? null
              : _brandController.text.trim(),
          'phone': _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          'isAvailable': true,
          'createdBy': _managerUidController.text.trim().isEmpty
              ? null
              : _managerUidController.text.trim(),
        };

        await ref.read(stationsCrudProvider.notifier).addStation(stationData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Station enregistrée avec succès")),
          );
          Navigator.pop(context); // Retour automatique
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Erreur : $e")),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nouvelle Station")),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildField(_nameController, "Nom de la station",
                        Icons.local_gas_station),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: _buildField(
                                _latController, "Latitude", Icons.location_on,
                                isNum: true)),
                        const SizedBox(width: 8),
                        Expanded(
                            child: _buildField(
                                _lngController, "Longitude", Icons.location_on,
                                isNum: true)),
                        IconButton(
                          icon: const Icon(Icons.my_location,
                              color: AppColors.primary),
                          onPressed: _getCurrentLocation,
                        ),
                      ],
                    ),
                    _buildField(
                        _brandController,
                        "Marque (Total, Shell, SONAP)",
                        Icons.branding_watermark),
                    _buildField(_phoneController, "Téléphone (optionnel)",
                        Icons.phone),
                    _buildField(
                        _fuelTypesController,
                        "Types de carburant (ex: Essence, Gazole)",
                        Icons.ev_station),
                    _buildField(_hoursController, "Horaires (ex: 24h/24)",
                        Icons.access_time),
                    _buildField(
                        _managerUidController,
                        "UID du Gérant (Firebase ID)",
                        Icons.admin_panel_settings),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: _addStation,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        icon: const Icon(Icons.save),
                        label: const Text("ENREGISTRER LA STATION",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildField(
      TextEditingController controller, String label, IconData icon,
      {bool isNum = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNum
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: (value) => value!.isEmpty ? "Champ requis" : null,
    );
  }
}
