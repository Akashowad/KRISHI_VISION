import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return android;
      default:
        throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDqwGAKQQcCd_mZPBAk3pMunjvz6XtRkJg',
    authDomain: 'krishi-vision-3b1bd.firebaseapp.com',
    projectId: 'krishi-vision-3b1bd',
    storageBucket: 'krishi-vision-3b1bd.firebasestorage.app',
    messagingSenderId: '759886839324',
    appId: '1:759886839324:web:00000000000000000000',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDqwGAKQQcCd_mZPBAk3pMunjvz6XtRkJg',
    appId: '1:759886839324:android:1872560d0e9fe84e2a69d9',
    messagingSenderId: '759886839324',
    projectId: 'krishi-vision-3b1bd',
    storageBucket: 'krishi-vision-3b1bd.firebasestorage.app',
  );
}
