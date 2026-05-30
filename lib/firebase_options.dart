import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Project này chỉ cấu hình Android.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Project này chỉ cấu hình Android.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDrQitKi5e22CJjJA86n-HQ1pWcIJ19WKA',
    appId: '1:170159514864:android:886aab906abc769203ce35',
    messagingSenderId: '170159514864',
    projectId: 'untitled-b1c1e',
    storageBucket: 'untitled-b1c1e.firebasestorage.app',
  );

}