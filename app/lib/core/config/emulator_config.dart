import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Points the app at the Firebase Emulator Suite (ports match firebase.json).
class EmulatorConfig {
  EmulatorConfig._();

  static const functionsRegion = 'asia-southeast1';

  /// Off by default (real Firebase). Turn on with
  /// `flutter run --dart-define=USE_EMULATORS=true`.
  static const enabled = bool.fromEnvironment('USE_EMULATORS');

  /// The Android emulator reaches the host machine through 10.0.2.2.
  static String get host =>
      defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';

  static Future<void> connect() async {
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    await FirebaseStorage.instance.useStorageEmulator(host, 9199);
    FirebaseFunctions.instanceFor(region: functionsRegion)
        .useFunctionsEmulator(host, 5001);
  }
}
