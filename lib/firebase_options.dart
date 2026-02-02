// File generated manually based on provided config files.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;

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
        return ios; // Reuse iOS for macOS if needed
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC8Oqa4bZ46RSMqOw443ZaCItxs4J2y1_M',
    appId: '1:284922345901:web:placeholder', // Placeholder to prevent crash on web
    messagingSenderId: '284922345901',
    projectId: 'food-loop-58719',
    authDomain: 'food-loop-58719.firebaseapp.com',
    storageBucket: 'food-loop-58719.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAdtgrGOYnVPmp6n4y32cjfhh7fbCPeSqk',
    appId: '1:284922345901:android:90044d353cca8027f48924',
    messagingSenderId: '284922345901',
    projectId: 'food-loop-58719',
    storageBucket: 'food-loop-58719.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC8Oqa4bZ46RSMqOw443ZaCItxs4J2y1_M',
    appId: '1:284922345901:ios:0dc068fc554b7d87f48924',
    messagingSenderId: '284922345901',
    projectId: 'food-loop-58719',
    storageBucket: 'food-loop-58719.firebasestorage.app',
    iosClientId: '284922345901-103glfedal2j6dfurvh8canl075hae7p.apps.googleusercontent.com',
    iosBundleId: 'com.foodloop.rakshan.live',
  );
}
