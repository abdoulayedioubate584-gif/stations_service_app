# GUIDE RAPIDE : Prochaines Étapes après Compilation

## 🎯 Objectif Immédiat

Passer de **compilation réussie** à **app fonctionnelle avec données réelles**.

---

## Phase 1 : Firebase Configuration (URGENT)

### Pourquoi

L'app compile mais utilise des clés Firebase placeholder. Sans vraies clés, aucune authentification ou données Firestore ne fonctionnera.

### Comment

**Option A : Vous avez déjà un projet Firebase**

1. Aller à https://console.firebase.google.com
2. Sélectionner votre projet `stations-guinee`
3. Pour chaque plateforme (Web, Android, iOS) :
   - Cliquer sur l'app → Paramètres
   - Copier les clés
   - Remplacer dans `lib/firebase_options.dart`

**Option B : Créer un nouveau projet Firebase**

1. Aller à https://console.firebase.google.com
2. Cliquer **Créer un projet**
   - Nom : `stations-guinee`
   - Google Analytics : optionnel
3. Ajouter une app Web + Android + iOS
4. Télécharger les configs
5. Suivre Option A

### Fichier à mettre à jour

```
lib/firebase_options.dart
```

**Exemple** (remplacer xxx par vraies valeurs):

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyD...xxx...',
  appId: '1:123456789:web:abcdef...',
  messagingSenderId: '123456789',
  projectId: 'stations-guinee',
  authDomain: 'stations-guinee.firebaseapp.com',
  databaseURL: 'https://stations-guinee.firebaseio.com',
  storageBucket: 'stations-guinee.appspot.com',
  measurementId: 'G-XXXXXXXX',
);
```

---

## Phase 2 : Tester Localement

### Commandes

```bash
# Nettoyage complet
flutter clean
flutter pub get

# Sur émulateur/appareil
flutter run

# Logs
flutter logs
```

### Tester Manuellement

1. ✅ App lance → SplashScreen
2. ✅ SplashScreen redirection → AuthScreen
3. ✅ Créer compte (email + mot de passe)
4. ✅ Connexion fonctionnelle → HomeScreen
5. ✅ Stations affichées sur la liste/carte
6. ✅ Cliquer sur station → détails
7. ✅ Ajouter favoris → l'icône change

### Si Erreur

- Vérifier Firebase Console → Authentication (Email/Password activé ?)
- Vérifier Firebase Console → Firestore (existe ?)
- Vérifier règles Firestore (voir `FIRESTORE_RULES.md`)

---

## Phase 3 : Alimenter les Données

### Stations par Défaut

L'app ajoute automatiquement 3 stations lors du premier lancement (voir `splash_screen_clean.dart`).

Pour en ajouter plus :

1. Modifier `_getDefaultStations()` dans `splash_screen_clean.dart`
2. Ajouter coordonnées GPS réelles de Guinée
3. Réinstaller l'app : `flutter clean && flutter run`

### Coordonnées Guinée (Exemples)

```
Conakry Centre : 9.5412, -13.6789
Kindia : 10.0039, -10.9998
Mamou : 10.3833, -10.7667
Faranah : 9.9667, -10.7
Kindu : 2.9667, 25.5667 (ex: alternative)
```

---

## Prochaines Priorités (après test local)

1. **Android Build** : `flutter build apk --release`
2. **iOS Build** : `flutter build ios --release`
3. **Play Store** : Ajouter app, générer clé de signature
4. **App Store** : Xcode signing + provisioning profiles

Mais **d'abord** : Firebase setup + test local ! 🚀

---

## 📚 Ressources

- Firebase Flutter : https://firebase.flutter.dev/
- Firestore Security : https://firebase.google.com/docs/firestore/security
- Flutter Build : https://docs.flutter.dev/deployment
