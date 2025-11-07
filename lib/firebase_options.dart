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
        throw UnsupportedError('macOS is not supported.');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows is not supported.');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux is not supported.');
      default:
        throw UnsupportedError('Unknown platform ${defaultTargetPlatform}');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBuiBazWOVG5SyS-tr_EzFPEk8JCagpWAk',
    appId: '1:184886131787:android:83147177c04be7809f61ce',
    messagingSenderId: '184886131787',
    projectId: 'sma-by-divergent',
    storageBucket: 'sma-by-divergent.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBPDCDXz9-yHOgQzI9Im8RbJvwWaa0tklo',
    appId: '1:184886131787:ios:f2f6dd690687163f9f61ce',
    messagingSenderId: '184886131787',
    projectId: 'sma-by-divergent',
    storageBucket: 'sma-by-divergent.firebasestorage.app',
    iosBundleId: 'com.example.socialMediaApp',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCIIoGE2FRrwYdVlqCIYeySUnV1BWMUJwY',
    appId: '1:184886131787:web:748d43cc5707956e9f61ce',
    messagingSenderId: '184886131787',
    projectId: 'sma-by-divergent',
    authDomain: 'sma-by-divergent.firebaseapp.com',
    storageBucket: 'sma-by-divergent.firebasestorage.app',
    measurementId: 'G-TZFZSGQCXB',
  );
}
