import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import '../services/favorites_service.dart';

/// Notifier pour gérer les favoris
class FavoritesNotifier extends Notifier<AsyncValue<List<String>>> {
  @override
  AsyncValue<List<String>> build() {
    _loadFavorites();
    return const AsyncValue.loading();
  }

  /// Charger les favoris
  Future<void> _loadFavorites() async {
    state = const AsyncValue.loading();
    try {
      final favorites = await FavoritesService.getFavorites();
      state = AsyncValue.data(favorites);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Basculer le statut favori d'une station
  Future<void> toggleFavorite(String stationName) async {
    try {
      await FavoritesService.toggleFavorite(stationName);

      // Recharger les favoris
      await _loadFavorites();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Ajouter aux favoris
  Future<void> addFavorite(String stationName) async {
    try {
      await FavoritesService.addFavorite(stationName);
      await _loadFavorites();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Retirer des favoris
  Future<void> removeFavorite(String stationName) async {
    try {
      await FavoritesService.removeFavorite(stationName);
      await _loadFavorites();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Rafraîchir les favoris
  Future<void> refresh() async {
    await _loadFavorites();
  }
}

/// Provider pour les favoris
final favoritesNotifierProvider =
    NotifierProvider<FavoritesNotifier, AsyncValue<List<String>>>(() {
  return FavoritesNotifier();
});
