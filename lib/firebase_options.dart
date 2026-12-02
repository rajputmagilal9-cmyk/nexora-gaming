// GENERATED TEMPLATE — replace with the real file from `flutterfire configure`.
// This file is gitignored; it is shipped here only so the project compiles
// before Firebase is set up. In demo mode (AppConstants.useFirebaseBackend =
// false) it is never used. See FIREBASE_SETUP.md.
//
// To regenerate:  flutterfire configure --project=nexora-gaming
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  /// Placeholder options. REPLACE via `flutterfire configure`.
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform. '
          'Run `flutterfire configure` and replace this file.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:web:placeholder',
    messagingSenderId: '000000000000',
    projectId: 'nexora-gaming',
    authDomain: 'nexora-gaming.firebaseapp.com',
    storageBucket: 'nexora-gaming.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:android:placeholder',
    messagingSenderId: '000000000000',
    projectId: 'nexora-gaming',
    storageBucket: 'nexora-gaming.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:ios:placeholder',
    messagingSenderId: '000000000000',
    projectId: 'nexora-gaming',
    storageBucket: 'nexora-gaming.appspot.com',
    iosBundleId: 'com.nexora.gaming',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'PLACEHOLDER',
    appId: '1:000000000000:macos:placeholder',
    messagingSenderId: '000000000000',
    projectId: 'nexora-gaming',
    storageBucket: 'nexora-gaming.appspot.com',
    iosBundleId: 'com.nexora.gaming',
  );
}
