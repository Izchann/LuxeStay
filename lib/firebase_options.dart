import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart';

// Set to true to use Firebase Emulator for local development
const bool useFirebaseEmulator = kDebugMode; // Change to false if you want production Firebase while debugging

class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:web:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    authDomain: 'hotel-management-b0b8f.firebaseapp.com',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:android:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:ios:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
    iosClientId: 'YOUR_IOS_CLIENT_ID',
    iosBundleId: 'YOUR_IOS_BUNDLE_ID',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:macos:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
    iosClientId: 'YOUR_MACOS_CLIENT_ID',
    iosBundleId: 'YOUR_MACOS_BUNDLE_ID',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:windows:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
    authDomain: 'hotel-management-b0b8f.firebaseapp.com',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyBwFFeP_Bp4kRtl9mP3A4bOO-s4nCew2bY',
    appId: '1:354176762100:linux:a516a9bce784eb609c1ea1',
    messagingSenderId: '354176762100',
    projectId: 'hotel-management-b0b8f',
    storageBucket: 'hotel-management-b0b8f.firebasestorage.app',
    authDomain: 'hotel-management-b0b8f.firebaseapp.com',
  );

  static FirebaseOptions get currentPlatform {
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return android;
        case TargetPlatform.iOS:
          return ios;
        case TargetPlatform.macOS:
          return macos;
        case TargetPlatform.windows:
          return windows;
        case TargetPlatform.linux:
          return linux;
        default:
          throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.',
          );
      }
    } catch (e) {
      return web;
    }
  }
}
