// File ini dibuat manual berdasarkan google-services.json
// Untuk generate otomatis, jalankan: flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBvFqgxeNiArE5MGNZpn9P4SB00nxWHMcQ',
    appId: '1:1000859909448:android:20d7b9e8fd4eb55345c77d',
    messagingSenderId: '1000859909448',
    projectId: 'fluido-app',
    storageBucket: 'fluido-app.firebasestorage.app',
  );
}
