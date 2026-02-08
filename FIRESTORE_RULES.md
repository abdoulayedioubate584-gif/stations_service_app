# Firestore Security Rules pour Stations Guinée

Ajouter ces règles dans Firebase Console → Firestore → Règles:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Permettre la lecture publique des stations
    match /stations/{document=**} {
      allow read: if true;
      allow create, update, delete: if request.auth != null && isAdmin(request.auth.uid);
    }

    // Permettre les utilisateurs authentifiés de gérer leurs favoris
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
      allow create: if request.auth.uid != null;
    }

    // Fonction pour vérifier si l'utilisateur est administrateur
    function isAdmin(uid) {
      return exists(/databases/$(database)/documents/admins/$(uid));
    }
  }
}
```

## Ajouter un administrateur

1. Créer une collection `admins` dans Firestore
2. Ajouter un document avec l'ID du user admin
3. Exemple : Document ID = `abdoulaye@email.com`

Cela permettra à cet utilisateur de créer/modifier/supprimer des stations.
