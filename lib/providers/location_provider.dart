import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// État de la localisation
class LocationState {
  final Position? position;
  final bool isLoading;
  final String? error;

  const LocationState({
    this.position,
    this.isLoading = false,
    this.error,
  });

  LocationState copyWith({
    Position? position,
    bool? isLoading,
    String? error,
  }) {
    return LocationState(
      position: position ?? this.position,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier pour gérer la localisation
class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() {
    return const LocationState();
  }

  /// Initialiser la localisation
  Future<void> init() async {
    await getCurrentLocation();
  }

  /// Obtenir la position actuelle
  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Vérifier les permissions
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoading: false,
          error: 'Permission de localisation refusée définitivement.\n'
              'Activez-la dans les paramètres.',
        );
        return;
      }

      if (permission == LocationPermission.denied) {
        state = state.copyWith(
          isLoading: false,
          error: 'Permission de localisation refusée.',
        );
        return;
      }

      // Obtenir la position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );

      state = state.copyWith(
        position: position,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la récupération de votre position: $e',
      );
    }
  }

  /// Rafraîchir la localisation
  Future<void> refreshLocation() async {
    await getCurrentLocation();
  }
}

/// Provider pour la localisation
final locationProvider = NotifierProvider<LocationNotifier, LocationState>(() {
  return LocationNotifier();
});
