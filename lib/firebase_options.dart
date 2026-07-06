// Generated from google-services.json (project: expituni)
// Re-run `flutterfire configure` to regenerate for additional platforms.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
        return windows;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBubuS8xovurrD6WfdmnlDn2aAj-9MWAyo',
    appId: '1:314165893829:web:PLACEHOLDER',
    messagingSenderId: '314165893829',
    projectId: 'expituni',
    authDomain: 'expituni.firebaseapp.com',
    storageBucket: 'expituni.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBubuS8xovurrD6WfdmnlDn2aAj-9MWAyo',
    appId: '1:314165893829:android:fee8b95fb0cf6ca18daeac',
    messagingSenderId: '314165893829',
    projectId: 'expituni',
    storageBucket: 'expituni.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBubuS8xovurrD6WfdmnlDn2aAj-9MWAyo',
    appId: '1:314165893829:ios:PLACEHOLDER',
    messagingSenderId: '314165893829',
    projectId: 'expituni',
    storageBucket: 'expituni.firebasestorage.app',
    iosBundleId: 'com.tunisiaexplorer.tunisiaExplorer',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBubuS8xovurrD6WfdmnlDn2aAj-9MWAyo',
    appId: '1:314165893829:ios:PLACEHOLDER',
    messagingSenderId: '314165893829',
    projectId: 'expituni',
    storageBucket: 'expituni.firebasestorage.app',
    iosBundleId: 'com.tunisiaexplorer.tunisiaExplorer',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBubuS8xovurrD6WfdmnlDn2aAj-9MWAyo',
    appId: '1:314165893829:web:PLACEHOLDER',
    messagingSenderId: '314165893829',
    projectId: 'expituni',
    authDomain: 'expituni.firebaseapp.com',
    storageBucket: 'expituni.firebasestorage.app',
  );
}
