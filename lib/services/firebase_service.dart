import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Historical note: this file used to inline a `FirebaseOptions(...)`
// for kIsWeb that exposed the project's API key AND used an Android
// `appId` (which would have failed at runtime on web anyway — see
// audit item C2). The hardcoded config has been removed.
//
// To re-enable Firebase on web:
//   1. Register a proper web app in the Firebase Console (currently
//      only an Android app is registered, see
//      habits-app-915f2.firebaseapp.com → Project settings).
//   2. Run:
//        dart pub global activate flutterfire_cli
//        flutterfire configure --platforms=web,android,ios
//      which writes a gitignored `lib/firebase_options.dart` with
//      per-platform config.
//   3. Restore the `Firebase.initializeApp(options: ...)` call here
//      and import `firebase_options.dart`.
//
// Until then, web builds skip Firebase initialization entirely —
// they're effectively a thin shell that can render the Flutter UI
// but cannot hit any Firestore data.

class FirebaseService {
  static bool _initialized = false;

  /// Initialize Firebase
  static Future<void> initialize() async {
    if (_initialized) return;

    if (kIsWeb) {
      // Web Firebase is intentionally not initialized — see the file
      // header. If a future PR adds the flutterfire-generated
      // firebase_options.dart, replace this branch with
      // `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
      _initialized = true;
      return;
    }

    await Firebase.initializeApp();
    // Enable offline persistence for Firestore
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    _initialized = true;
  }

  // Firestore helpers
  static CollectionReference usersCollection = 
      FirebaseFirestore.instance.collection('users');
  
  static CollectionReference habitsCollection(String uid) =>
      usersCollection.doc(uid).collection('habits');
  
  static CollectionReference cyclesCollection(String uid) =>
      usersCollection.doc(uid).collection('cycles');

  /// Save user data
  static Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    await usersCollection.doc(uid).set(data, SetOptions(merge: true));
  }

  /// Get user data
  static Future<DocumentSnapshot> getUserData(String uid) async {
    return usersCollection.doc(uid).get();
  }
}

