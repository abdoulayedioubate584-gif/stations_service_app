# Configuration Firebase pour Stations Guinée

## Étapes pour configurer Firebase

### 1. Créer un projet Firebase

- Aller à [Firebase Console](https://console.firebase.google.com/)
- Cliquer sur **"Créer un projet"**
- Nommer le projet : `stations-guinee`
- Activer Google Analytics (optionnel)

### 2. Ajouter des applications

#### Web

- Dans Firebase Console, cliquer sur **+ Ajouter une application** → **Web**
- Enregistrer comme : `stations-guinee-web`
- Copier la configuration Firebase et noter:
  - `apiKey`
  - `appId`
  - `messagingSenderId`
  - `projectId`
  - `authDomain`
  - `storageBucket`
  - `measurementId`

#### Android

- Cliquer sur **+ Ajouter une application** → **Android**
- **Package name** : `com.abdoulaye.stations_guinee` (ou votre package)
- **SHA-1 fingerprint** : Obtenir via `flutter run` ou `keytool`
- Télécharger `google-services.json` → placer dans `android/app/`
- Note: Les clés seront dans cette configuration

#### iOS

- Cliquer sur **+ Ajouter une application** → **iOS**
- **Bundle ID** : `com.abdoulaye.stationsGuinee`
- Télécharger `GoogleService-Info.plist` → placer dans `ios/Runner/`

### 3. Remplir `lib/firebase_options.dart`

Remplacer les placeholder par les vraies clés obtenues dans Firebase Console:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'VOTRE_WEB_API_KEY_ICI',
  appId: 'VOTRE_WEB_APP_ID_ICI',
  messagingSenderId: 'VOTRE_MESSAGING_SENDER_ID_ICI',
  projectId: 'stations-guinee',
  authDomain: 'stations-guinee.firebaseapp.com',
  databaseURL: 'https://stations-guinee.firebaseio.com',
  storageBucket: 'stations-guinee.appspot.com',
  measurementId: 'VOTRE_MEASUREMENT_ID_ICI',
);
```

### 4. Activer les services Firebase

- **Authentication** : Cliquer → Activer **Email/Password**
- **Firestore** : Cliquer → Créer une base de données (Mode dev pour développement)
- **Sécurité** : Ajouter des règles de sécurité (voir `FIRESTORE_RULES.md`)

### 5. Tester la configuration

```bash
flutter run
```

## Troubleshooting

- **Erreur "FirebaseOptions not initialized"** : Vérifier que les clés sont correctes
- **Erreur d'authentification** : Vérifier que Email/Password est activé dans Firebase Console
- **Erreur Firestore** : Vérifier les règles de sécurité et les permissions
