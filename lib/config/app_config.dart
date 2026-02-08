/// Configuration globale de l'application
class AppConfig {
  // Application Info
  static const String appName = "Stations Guinée";
  static const String appVersion = "1.0.0";
  static const String appBuild = "1";
  
  // Package Info
  static const String packageName = "com.stations_service.app";
  
  // Pays & Région
  static const String country = "Guinée";
  static const String countryCode = "GN";
  static const String language = "fr";
  
  // Limites de la couverture
  static const double defaultLat = 9.5412;
  static const double defaultLng = -13.6752;
  static const double mapZoom = 13.0;
  
  // Configuration Google Maps
  static const bool useMapMarkers = true;
  static const bool enableMyLocationButton = true;
  static const bool enableMapToolbar = true;
  
  // Configuration Localisation
  static const int locationTimeout = 30; // secondes
  static const int locationAccuracy = 21; // meters - HIGH ACCURACY
  static const int locationUpdateInterval = 5000; // ms
  
  // Configuration Favoriteurs
  static const int maxFavorites = 100;
  static const bool syncFavoritesCloud = false; // À implémenter
  
  // Configuration Recherche
  static const int maxSearchResults = 50;
  static const bool enableOfflineSearch = true;
  
  // Configuration Réseau
  static const int httpTimeout = 30; // secondes
  static const bool useHTTPS = true;
  
  // Paramètres UI
  static const double mapHeightRatio = 0.6; // 60% de la hauteur
  static const double listHeightRatio = 0.4; // 40% de la hauteur
  
  // Animations
  static const int animationDuration = 300; // ms
  static const bool enableAnimations = true;
  
  // Logging
  static const bool enableDebugLogging = true;
  static const bool enableAnalytics = false; // À implémenter
  
  // Version minimale Android
  static const int minAndroidSdk = 21;
  
  // Contact & Support
  static const String supportEmail = "support@stations-guinee.app";
  static const String appWebsite = "https://stations-guinee.app";
  
  // À propos
  static const String developedBy = "Votre Équipe";
  static const String year = "2026";
}
