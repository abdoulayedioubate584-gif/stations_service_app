#  Stations Service App - Version Optimisée pour Guinée

[![Flutter](https://img.shields.io/badge/Flutter-v3.3+-blue)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

Application mobile Flutter pour localiser les stations-service en Guinée avec Google Maps.

Ce dépôt contient une application **multi-rôles** (admin / station / utilisateur) qui fonctionne :

- en **mode démo (local)** : stockage via `SharedPreferences` (aucun backend requis)
- en **mode Firebase** (optionnel) : Firestore + Auth (à activer/configurer)

##  Fonctionnalités

###  Principales
-  **Carte interactive** - Affichage des stations sur Google Maps
-  **Localisation en temps réel** - GPS intégré pour votre position
-  **Recherche avancée** - Trouver des stations par nom ou type de carburant
-  **Favoris** - Sauvegarder vos stations préférées
-  **Directions** - Intégration directe avec Google Maps pour les itinéraires
-  **Interface optimisée** - Design moderne et responsive

###  Rôles (RBAC)

- **Utilisateur (`user`)**
  - consulte la carte et la liste
  - recherche / filtre
  - gère son profil (photo depuis la galerie)
- **Station-service (`station`)**
  - accède à la gestion de sa station (profil + statut carburant)
  - met à jour l'état **DISPONIBLE/INDISPONIBLE**
- **Administrateur (`admin`)**
  - accès complet (dashboard admin, ajout station, etc.)
  - accès aux écrans station (pour support/contrôle)

### 🇬🇳 Spécifique à la Guinée
- 16+ stations-service référencées
- Couverture des zones: Conakry, Kindia, Mamou
- Horaires et types de carburant à jour
- Optimisé pour les réseaux lents

##  Démarrage Rapide

### Installation

```bash
# Cloner le projet
git clone <repo_url>
cd stations_service_app

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

### Configuration Google Maps

1. Obtenir une clé API: [Google Cloud Console](https://console.cloud.google.com)
2. Activer les APIs: Maps, Places, Geolocation
3. Ajouter la clé dans `android/app/src/main/AndroidManifest.xml`

##  Dépendances Principales

```yaml
google_maps_flutter: ^2.5.0      # Cartes
geolocator: ^11.0.0              # Localisation GPS
url_launcher: ^6.2.5             # Directions
flutter_riverpod: ^2.4.0         # Gestion d'état
shared_preferences: ^2.2.2       # Stockage local
```

##  Architecture

```
lib/
├── main.dart                    # Point d'entrée
├── config/
│   └── app_theme.dart          # Thème Material 3
├── constants/
│   └── app_constants.dart      # Constantes globales
├── models/
│   └── station.dart            # Modèle Station
├── providers/
│   ├── location_provider.dart   # Gestion localisation
│   ├── stations_provider.dart   # Liste des stations
│   ├── favorites_provider.dart  # Gestion favoris
│   └── search_filter_provider.dart # Recherche/filtrage
├── services/
│   ├── google_maps_service.dart # Service Maps
│   └── favorites_service.dart   # Persistance favoris
├── screens/
│   ├── home_screen.dart        # Accueil (carte/liste) + recherche
│   ├── station_status_screen.dart  # Station: statut carburant
│   ├── station_profile_screen.dart # Station: profil station
│   ├── profile_screen.dart     # Profil utilisateur + photo galerie
│   └── map_screen.dart         # Ancien écran carte (si utilisé)
└── widgets/
    ├── stations_map_widget.dart
    ├── stations_list_widget.dart
    └── search_and_filter_bar.dart
```

##  Fonctionnement (explication "métier")

### 1) Mode Démo vs Firebase

- **Mode démo** (actuellement forcé dans ce projet)
  - Auth simulée via `FirebaseAuthService` (fichier: `lib/services/firebase_service.dart`)
  - Stations stockées dans `SharedPreferences` sous la clé `mock_stations`
  - Rôle stocké sous la clé `demo_user_role`
  - Email stocké sous la clé `demo_user_email`
- **Mode Firebase** (optionnel)
  - `RoleProtectedRoute` bloque les écrans selon le rôle
  - les stations sont dans la collection `stations`
  - les utilisateurs (rôle) devraient être dans la collection `users`

### 2) Source unique des stations (Single Source of Truth)

Le provider `stationsCrudProvider` (fichier: `lib/providers/firebase_stations_provider.dart`) est la **source de vérité** pour :

- charger la liste des stations
- ajouter / modifier / supprimer
- normaliser `hasFuel -> isAvailable`

### 3) Affichage Carte/Liste

- L'écran `HomeScreen` affiche soit :
  - la **carte** (`StationsMapWidget`)
  - la **liste** (`StationsListWidget`)
- Le choix **Vue carte / Vue liste** est stocké globalement via Riverpod :
  - `isMapViewProvider` (fichier: `lib/providers/view_mode_provider.dart`)
- Le bouton flottant a été supprimé: le changement se fait dans le **menu (Drawer)**.

### 4) Gestion station (gérant)

- `StationStatusScreen` : permet au rôle `station` de signaler DISPONIBLE/INDISPONIBLE
- `StationProfileScreen` : permet de modifier les informations de sa station
- La station du gérant est trouvée par `createdBy` (lié à l'email en mode démo).

### 5) Photo de profil

- `ProfileScreen` permet de choisir une photo depuis la galerie (`image_picker`)
- En mode démo, le chemin du fichier est stocké sous une clé par utilisateur:
  - `demo_user_photo_path_<email>`

## 🎨 Fonctionnalités UI/UX

### Recherche et Filtrage
- Recherche par nom de station
- Filtrage par type de carburant
- Résultats en temps réel

### Gestion des Favoris
-  Ajouter/Retirer des favoris
- Persistance locale avec SharedPreferences
- Synchronisation instantanée

### Carte Interactive
- Marqueurs avec icônes spécifiques
- Pop-ups informatifs
- Zoom et pan fluides
- Bouton "Ma position"

##  Données

### Stations Incluses

#### Conakry (Kaloum, Ratoma, Kindia)
- Station Total Kipé (24h+)
- Station Shell Madina (24h/24)
- Station Oilibya Kaloum
- Station Texaco Ratoma
- Autres...

#### Province
- Kindia: Total, Shell, Oilibya
- Mamou: Total, Oilibya
- Route Nationale: Station SONAP

**Total: 16+ stations** avec infos à jour

##  Performance

- **Taille APK**: ~50-60 MB
- **Dépendances**: Minimales et optimisées
- **Réseau**: Fonctionne avec connexions lentes
- **Batterie**: Localisation efficace
- **Stockage**: Minimal, 5-10 MB

##  Permissions

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />

<!-- Photo de profil (galerie) -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission
    android:name="android.permission.READ_EXTERNAL_STORAGE"
    android:maxSdkVersion="32" />
```

##  Guide de test (pour démontrer le projet)

### Test rôles

1. Ouvrir `AuthScreen`
2. Se connecter / s'inscrire en :
   - `admin`
   - `station`
   - `user`
3. Vérifier le menu (`AppDrawer`) :
   - admin voit **ADMINISTRATION**
   - station voit **GESTION STATION**
   - user ne voit ni admin ni station

### Test station (carburant)

1. Se connecter en `station`
2. Menu → **Statut de ma station**
3. Basculer DISPONIBLE/INDISPONIBLE
4. Vérifier le badge sur la liste/carte.

### Test photo profil

1. Menu → **Mon profil**
2. Cliquer **Choisir une photo**
3. Sélectionner une image
4. Vérifier que l'image reste après redémarrage de l'app.

## 📱 Compatibilité

- **Android**: 5.0+ (API 21+)
- **iOS**: 11.0+
- **Résolutions**: Téléphones et tablettes

## 🧪 Développement

```bash
# Analyser le code
flutter analyze

# Exécuter les tests
flutter test

# Build debug
flutter build apk --debug

# Build release
flutter build apk --release
```

## 📚 Documentation

- [Guide de Déploiement](DEPLOYMENT_GUIDE.md)
- [Améliorations](IMPROVEMENTS.md)
- [Flutter Docs](https://flutter.dev)

## 🤝 Contribution

Les contributions sont bienvenues! 

1. Fork le projet
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit (`git commit -m 'Add AmazingFeature'`)
4. Push (`git push origin feature/AmazingFeature`)
5. Open une Pull Request

## 📝 Licence

MIT License - voir [LICENSE](LICENSE) pour détails

## 📞 Support

Pour toute question ou problème:
- Créer une issue sur GitHub
- Vérifier le [Guide de Déploiement](DEPLOYMENT_GUIDE.md)

## 🎯 Roadmap

- [ ] Backend pour stations dynamiques
- [ ] Prix du carburant en temps réel
- [ ] Avis et commentaires
- [ ] Historique des visites
- [ ] Push notifications
- [ ] Offline mode complet
- [ ] Support iPad

## 📈 Statistiques

- **Stations**: 16+
- **Villes**: 3+ (Conakry, Kindia, Mamou)
- **Couverture**: Guinée (expansion prévue)
- **Utilisateurs**: À surveiller

---

**Version**: 1.0.0  
**Dernière mise à jour**: Janvier 2026  
**Statut**: ✅ Production-ready
