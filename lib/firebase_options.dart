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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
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

  // Values from google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBHF4Q-tyvEtrMApH2wh4eG-XmHRSfjO8c',
    appId: '1:948795504766:android:3db566b15f64b427bc402f',
    messagingSenderId: '948795504766',
    projectId: 'mobile-project-33193',
    storageBucket: 'mobile-project-33193.firebasestorage.app',
  );

  // Web configuration - uses same project
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBHF4Q-tyvEtrMApH2wh4eG-XmHRSfjO8c',
    appId: '1:948795504766:web:3db566b15f64b427bc402f',
    messagingSenderId: '948795504766',
    projectId: 'mobile-project-33193',
    storageBucket: 'mobile-project-33193.firebasestorage.app',
    authDomain: 'mobile-project-33193.firebaseapp.com',
  );

  // Windows configuration - uses same project
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBHF4Q-tyvEtrMApH2wh4eG-XmHRSfjO8c',
    appId: '1:948795504766:android:3db566b15f64b427bc402f',
    messagingSenderId: '948795504766',
    projectId: 'mobile-project-33193',
    storageBucket: 'mobile-project-33193.firebasestorage.app',
  );
}
