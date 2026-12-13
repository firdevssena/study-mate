// Firebase settings for the studymate-focus-app project. These identify the
// app to Firebase and are not secrets; access is enforced by firestore.rules.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.android => android,
    _ => ios,
  };

  static const ios = FirebaseOptions(
    apiKey: 'AIzaSyDq9k6LQf8MDXSZI4cOioT4VQLF8AECzzw',
    appId: '1:157917471620:ios:afd37350c027a87e17f3d1',
    messagingSenderId: '157917471620',
    projectId: 'studymate-focus-app',
    storageBucket: 'studymate-focus-app.firebasestorage.app',
    iosBundleId: 'app.studymate.studyMate',
    iosClientId: '157917471620-2gf1ghfba5b5890f3brcbdf93iddak0r.apps.googleusercontent.com',
  );

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyB8Y-aa0lz8hQpNC7lxnHgczvVqU2hpewQ',
    appId: '1:157917471620:android:2f51ade20033ee6617f3d1',
    messagingSenderId: '157917471620',
    projectId: 'studymate-focus-app',
    storageBucket: 'studymate-focus-app.firebasestorage.app',
  );
}
