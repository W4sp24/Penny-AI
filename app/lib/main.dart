import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/emulator_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: run `flutterfire configure` once the Firebase project exists and
  // replace these placeholder options with DefaultFirebaseOptions.currentPlatform.
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'demo-api-key',
      appId: '1:000000000000:android:0000000000000000',
      messagingSenderId: '000000000000',
      projectId: 'demo-penny-ai',
      storageBucket: 'demo-penny-ai.appspot.com',
    ),
  );

  // NFR-07: keep Firestore offline persistence on.
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);

  if (kDebugMode) {
    await EmulatorConfig.connect();
  }

  runApp(const PennyApp());
}
