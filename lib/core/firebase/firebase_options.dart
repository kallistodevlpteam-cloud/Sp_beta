// Generated from official Firebase config files for project: kallisto-db
// iOS  → GoogleService-Info.plist
// Android → google-services.json
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  // ─── iOS ─────────────────────────────────────────────────────────────────
  // Source: GoogleService-Info.plist
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDwFJZKT9NZcjDCkrkjiC1s3X_Z8gt4XJ4',
    appId: '1:965386376567:ios:c3b34b5c832c62ecbb3d72',
    messagingSenderId: '965386376567',
    projectId: 'kallisto-db',
    storageBucket: 'kallisto-db.firebasestorage.app',
    iosClientId: '965386376567-8bucb9cvv3uk7k8i680544ik4l91umjk.apps.googleusercontent.com',
    iosBundleId: 'Spkallisto',
  );

  // ─── Android ─────────────────────────────────────────────────────────────
  // Source: android_google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD9tLBNXgP7sE9O7dWRyZs_EojbAULuEI8',
    appId: '1:965386376567:android:95d713e0d140485abb3d72',
    messagingSenderId: '965386376567',
    projectId: 'kallisto-db',
    storageBucket: 'kallisto-db.firebasestorage.app',
  );

  // ─── Web ─────────────────────────────────────────────────────────────────
  // Source: Firebase Console → Web app config snippet
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDrDUJuR_VjoTzUJndF9ZylLNv06l1Gf1o',
    authDomain: 'kallisto-db.firebaseapp.com',
    projectId: 'kallisto-db',
    storageBucket: 'kallisto-db.firebasestorage.app',
    messagingSenderId: '965386376567',
    appId: '1:965386376567:web:8c1df68fdbb5ede1bb3d72',
    measurementId: 'G-4QZJPLJP12',
  );
}
