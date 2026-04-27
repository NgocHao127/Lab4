import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter_test/flutter_test.dart' show isWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDKBSrG-S3GeNwLKgnVybpBRVUYYqEM32Q',
    appId: '1:506249282583:android:844bed2bd2694359e7c852',
    messagingSenderId: '506249282583',
    projectId: 'contact-app-851d5',
    databaseURL:
        'https://contact-app-851d5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'contact-app-851d5.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDKBSrG-S3GeNwLKgnVybpBRVUYYqEM32Q',
    appId: '1:506249282583:ios:placeholder',
    messagingSenderId: '506249282583',
    projectId: 'contact-app-851d5',
    databaseURL:
        'https://contact-app-851d5-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'contact-app-851d5.firebasestorage.app',
    iosBundleId: 'com.example.lab4',
  );
}
