# 📱 Stations Guinée - Application Améliorée

Application Flutter pour localiser les stations-service en Guinée avec une expérience utilisateur optimisée.

## ✨ Améliorations Apportées

### 1. **Architecture Modulaire**
- Séparation claire entre modèles, providers, services et widgets
- Structure de dossiers organisée et scalable
- Meilleure maintenabilité du code

### 2. **Gestion d'État avec Riverpod**
- Utilisation de `flutter_riverpod` pour une gestion d'état réactive
- `LocationProvider` pour gérer la localisation de l'utilisateur
- `StationsProvider` pour les données des stations
- Meilleure performance et réactivité

### 3. **Modèle Station Amélioré**
- Méthode `copyWith()` pour créations immutables
- Sérialisation JSON (`toJson()` / `fromJson()`)
- Implémentation de `==` et `hashCode`
- Meilleure toString() pour le débogage

### 4. **Gestion des Erreurs Robuste**
- Gestion complète des permissions de localisation
- Messages d'erreur utilisateur-friendly
- Capacité de réessai avec `refreshLocation()`
- Timeout configurable

### 5. **Services Réutilisables**
- `GoogleMapsService` pour les interactions avec Maps
- Logique métier séparée des widgets
- Facilité de test et de maintenance

### 6. **Widgets Composables**
- `StationsMapWidget` - Affichage de la carte
- `StationsListWidget` - Liste des stations
- Réutilisabilité et testabilité

### 7. **Thème Material 3**
- Thème light et dark mode
- Respect du système du téléphone
- Design cohérent et moderne
- Couleurs basées sur Material Design 3

### 8. **Constantes Centralisées**
- Toutes les valeurs magiques dans `app_constants.dart`
- Facilité de maintenance et configuration
- Point unique de vérité

## 📁 Structure du Projet

```
lib/
├── main.dart                 # Point d'entrée de l'application
├── config/
│   └── app_theme.dart       # Configuration du thème
├── constants/
│   └── app_constants.dart   # Constantes globales
├── models/
│   └── station.dart         # Modèle Station amélioré
├── providers/
│   ├── location_provider.dart   # Provider pour la localisation
│   └── stations_provider.dart   # Provider pour les stations
├── services/
│   └── google_maps_service.dart # Service Google Maps
├── screens/
│   └── map_screen.dart      # Écran principal refactorisé
└── widgets/
    ├── stations_map_widget.dart    # Widget de la carte
    └── stations_list_widget.dart   # Widget de la liste
```

## 🚀 Démarrage

### Prérequis
- Flutter >=3.3.0
- Google Maps API key

### Installation

1. Cloner le projet
```bash
git clone <repo_url>
cd stations_service_app
```

2. Installer les dépendances
```bash
flutter pub get
```

3. Configurer Google Maps (Android & iOS)

4. Lancer l'application
```bash
flutter run
```

## 📦 Dépendances

- **flutter_riverpod** - Gestion d'état réactive
- **google_maps_flutter** - Intégration Google Maps
- **geolocator** - Accès à la localisation
- **url_launcher** - Lancement des URLs

## 🔄 Prochaines Étapes Recommandées

1. **Persistance des données**
   - Ajouter `hive` ou `shared_preferences` pour sauvegarder les favoris

2. **Données dynamiques**
   - Connecter une API backend pour récupérer les stations

3. **Recherche et filtrage**
   - Ajouter recherche par nom
   - Filtrer par type de carburant

4. **Notifications**
   - Notifications de stations proches
   - Alertes de prix

5. **Tests**
   - Tests unitaires pour les providers
   - Tests widget pour les widgets

6. **Performance**
   - Pagination de la liste des stations
   - Mise en cache des données

## 📝 Licence

Ce projet est sous licence MIT.

---

**Dernière mise à jour:** Janvier 2026
