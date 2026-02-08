import 'package:shared_preferences/shared_preferences.dart';

/// Service pour gérer les stations favorites
class FavoritesService {
  static const String _favoritesKey = 'favorite_stations';

  /// Obtient les stations favorites
  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  /// Ajoute une station aux favoris
  static Future<bool> addFavorite(String stationName) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    if (!favorites.contains(stationName)) {
      favorites.add(stationName);
      return await prefs.setStringList(_favoritesKey, favorites);
    }
    return true;
  }

  /// Supprime une station des favoris
  static Future<bool> removeFavorite(String stationName) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    favorites.remove(stationName);
    return await prefs.setStringList(_favoritesKey, favorites);
  }

  /// Vérifie si une station est favorite
  static Future<bool> isFavorite(String stationName) async {
    final favorites = await getFavorites();
    return favorites.contains(stationName);
  }

  /// Bascule le statut favori
  static Future<bool> toggleFavorite(String stationName) async {
    final isFav = await isFavorite(stationName);
    if (isFav) {
      return await removeFavorite(stationName);
    } else {
      return await addFavorite(stationName);
    }
  }
}
