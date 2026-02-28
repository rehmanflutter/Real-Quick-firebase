import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ── Android Config ──
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDL5TnVJv9vbVbmnDOQrC9sx1XfdlFYcRE',
    appId: '1:993753301377:android:52cf72dee9fa6f2d6aa880',
    messagingSenderId: '993753301377',
    projectId: 'tryto-e9a7d',
    storageBucket: 'tryto-e9a7d.appspot.com',
  );

  // ── iOS Config ──
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDL5TnVJv9vbVbmnDOQrC9sx1XfdlFYcRE',
    appId: '1:993753301377:ios:52cf72dee9fa6f2d6aa880',
    messagingSenderId: '993753301377',
    projectId: 'tryto-e9a7d',
    storageBucket: 'tryto-e9a7d.appspot.com',
    iosClientId:
        '993753301377-pmjd3aqcvq32irnb9nv4g1j01c4u3hrl.apps.googleusercontent.com',
    iosBundleId: 'com.example.eLearning',
  );

  // ── Web Config ──
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDL5TnVJv9vbVbmnDOQrC9sx1XfdlFYcRE',
    appId: '1:993753301377:web:52cf72dee9fa6f2d6aa880',
    messagingSenderId: '993753301377',
    projectId: 'tryto-e9a7d',
    storageBucket: 'tryto-e9a7d.appspot.com',
    authDomain: 'tryto-e9a7d.firebaseapp.com',
  );
}
