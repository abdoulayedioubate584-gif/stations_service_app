import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Configuration Firebase pour tous les plateformes
/// À remplacer avec vos vraies clés depuis Firebase Console
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  /// Web Firebase Config
  /// Remplacer avec vos vraies clés depuis Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSy...',
    appId: '1:...:web:...',
    messagingSenderId: '...',
    projectId: 'stations-guinee',
    authDomain: 'stations-guinee.firebaseapp.com',
    databaseURL: 'https://stations-guinee.firebaseio.com',
    storageBucket: 'stations-guinee.appspot.com',
    measurementId: 'G-...',
  );

  /// Android Firebase Config
  /// Remplacer avec vos vraies clés
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSy...',
    appId: '1:...:android:...',
    messagingSenderId: '...',
    projectId: 'stations-guinee',
    databaseURL: 'https://stations-guinee.firebaseio.com',
    storageBucket: 'stations-guinee.appspot.com',
  );

  /// iOS Firebase Config
  /// Remplacer avec vos vraies clés
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSy...',
    appId: '1:...:ios:...',
    messagingSenderId: '...',
    projectId: 'stations-guinee',
    databaseURL: 'https://stations-guinee.firebaseio.com',
    storageBucket: 'stations-guinee.appspot.com',
    iosBundleId: 'com.abdoulaye.stationsGuinee',
  );

  /// macOS Firebase Config
  /// Remplacer avec vos vraies clés
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSy...',
    appId: '1:...:macos:...',
    messagingSenderId: '...',
    projectId: 'stations-guinee',
    databaseURL: 'https://stations-guinee.firebaseio.com',
    storageBucket: 'stations-guinee.appspot.com',
    iosBundleId: 'com.abdoulaye.stationsGuinee',
  );
}
