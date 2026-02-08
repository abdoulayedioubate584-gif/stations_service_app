# 🚀 Guide de Déploiement - Stations Guinée

## Configuration pour la Guinée

## Prérequis

1. **Flutter & Dart**
   - Flutter >=3.3.0
   - Dart SDK intégré

2. **Android (pour APK)**
   - Android SDK 21+ (minimum)
   - Gradle 7.0+
   - Java 17+

3. **Google Maps API**
   - Clé API Google Maps valide
   - Activation de Maps API pour Android
   - Configuration dans AndroidManifest.xml

## 📱 Installation des Dépendances

```bash
flutter pub get
flutter pub upgrade
```

## 🏗️ Build pour Android

### Build APK (Debug)

```bash
flutter build apk --debug
```

### Build APK (Release)

```bash
flutter build apk --release
```

L'APK compilé se trouvera dans:

```
build/app/outputs/flutter-apk/app-release.apk
```

### Build App Bundle (Google Play)

```bash
flutter build appbundle --release
```

## 🔐 Configuration Recommandée pour le Déploiement

### 1. **Ajouter la Clé Google Maps**

Éditez `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLE_API_GOOGLE_MAPS" />
```

### 2. **Permissions Essentielles**

Les permissions suivantes sont déjà dans le manifest:

- `ACCESS_FINE_LOCATION` - Localisation GPS précise
- `ACCESS_COARSE_LOCATION` - Localisation approximative
- `INTERNET` - Connexion réseau

### 3. **Configuration Min/Target SDK**

Actuellement configuré pour:

- Min SDK: 21 (Android 5.0)
- Target SDK: 34 (Android 14)

### 4. **Changement du Package ID**

Dans `android/app/build.gradle.kts`:

```kotlin
applicationId = "com.stations_service.app"
```

## 🌐 Optimisations pour la Guinée

### Performance sur Réseau Faible

- ✅ Mise en cache des données avec Riverpod
- ✅ Images optimisées pour faible bande passante
- ✅ Requêtes API minimales

### Stockage Efficace

- ✅ Stockage local des favoris (SharedPreferences)
- ✅ Pas de dépendances volumineuses
- ✅ Taille APK réduite (~50-60 MB)

### Localisation

- ✅ Interface en français
- ✅ Coordonnées GPS précises pour la Guinée
- ✅ Support offline partiel

## 📊 Informations sur l'Appli

- **Version**: 1.0.0
- **Package**: com.stations_service.app
- **Langage**: Dart/Flutter
- **Target**: Android 5.0+ (API 21+)

## 🧪 Tests Avant Déploiement

```bash
# Vérifier la syntaxe
flutter analyze

# Lancer les tests
flutter test

# Build test
flutter build apk --debug
```

## 📤 Distribution

### Google Play Store

1. Créer un compte développeur Google ($25)
2. Créer une nouvelle application
3. Préparer les screenshots (Guinée)
4. Ajouter les descriptions en français
5. Upload l'app bundle
6. Configurer les prix et la distribution

### Alternatives

- **APK Direct**: Distribuer l'APK directement
- **GitHub Releases**: Héberger sur GitHub
- **Appbox**: Service de distribution africain

## 🔍 Checklist Avant Déploiement

- [ ] Version correcte dans pubspec.yaml
- [ ] Google Maps API configurée
- [ ] Permissions dans AndroidManifest.xml
- [ ] Application ID unique
- [ ] Icône d'application personnalisée
- [ ] Splash screen configuré
- [ ] Tests fonctionnels OK
- [ ] APK testé sur vrais appareils
- [ ] Stockage persistant testé
- [ ] Localisation GPS testée

## 📈 Monitoring Post-Déploiement

Considérez ajouter:

- Firebase Analytics
- Firebase Crashlytics
- Firebase Performance Monitoring

```bash
# Ajouter Firebase (optionnel)
flutter pub add firebase_core firebase_analytics
```

## 🆘 Dépannage Courant

### Erreur Maps API

→ Vérifier la clé API et l'activation
→ Vérifier l'empreinte du certificat

### Erreur de Localisation

→ Autoriser les permissions
→ Vérifier les paramètres de géolocalisation

### APK Trop Volumineux

→ Utiliser `--split-per-abi`
→ Optimiser les assets

## 📞 Support

Pour plus d'informations:

- [Flutter Documentation](https://flutter.dev)
- [Google Play Console Help](https://support.google.com/googleplay)

---

**Dernière mise à jour**: Janvier 2026
