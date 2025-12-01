// File generated manually from Firebase configuration
// Replace with `flutterfire configure` output for production

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAZvkmJRzoaqFrIaKUvcSvN18anZf_S18g',
    appId: '1:1024482375277:web:1863539d79df41d014f164',
    messagingSenderId: '1024482375277',
    projectId: 'fitstreak-51c3a',
    authDomain: 'fitstreak-51c3a.firebaseapp.com',
    storageBucket: 'fitstreak-51c3a.firebasestorage.app',
    measurementId: 'G-SJJSG3K8C3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAZvkmJRzoaqFrIaKUvcSvN18anZf_S18g',
    appId: '1:1024482375277:android:1863539d79df41d014f164',
    messagingSenderId: '1024482375277',
    projectId: 'fitstreak-51c3a',
    authDomain: 'fitstreak-51c3a.firebaseapp.com',
    storageBucket: 'fitstreak-51c3a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAZvkmJRzoaqFrIaKUvcSvN18anZf_S18g',
    appId: '1:1024482375277:ios:1863539d79df41d014f164',
    messagingSenderId: '1024482375277',
    projectId: 'fitstreak-51c3a',
    authDomain: 'fitstreak-51c3a.firebaseapp.com',
    storageBucket: 'fitstreak-51c3a.firebasestorage.app',
    iosClientId: '1024482375277-2ha4g6nne5fhltk5psm6ca8o1te0hee6.apps.googleusercontent.com',
    iosBundleId: 'com.sarath.fitstreak',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAZvkmJRzoaqFrIaKUvcSvN18anZf_S18g',
    appId: '1:1024482375277:ios:1863539d79df41d014f164',
    messagingSenderId: '1024482375277',
    projectId: 'fitstreak-51c3a',
    authDomain: 'fitstreak-51c3a.firebaseapp.com',
    storageBucket: 'fitstreak-51c3a.firebasestorage.app',
    iosClientId: '1024482375277-your-ios-client-id.apps.googleusercontent.com',
    iosBundleId: 'com.fitstreak.app',
  );
}
