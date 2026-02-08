/// Constantes globales de l'application

// Configuration de la carte
const double DEFAULT_ZOOM = 13.0;
const double DEFAULT_LAT = 9.5412;
const double DEFAULT_LNG = -13.6752;

// Délais
const Duration LOCATION_TIMEOUT = Duration(seconds: 30);
const Duration MAP_UPDATE_INTERVAL = Duration(seconds: 5);

// API URLs
const String GOOGLE_MAPS_BASE_URL = "https://www.google.com/maps/dir/";

// Configuration des permissions
const String LOCATION_PERMISSION_MSG = 
    "L'accès à votre localisation est nécessaire pour afficher les stations proches.";
