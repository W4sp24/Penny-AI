import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/emulator_config.dart';
import 'core/dev/demo_mode.dart'; // TEMPORARY-DEMO-MODE

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TEMPORARY-DEMO-MODE: skip Firebase completely while demo mode is on.
  // See core/dev/demo_mode.dart. Remove this `if` with demo mode.
  if (kDemoMode) {
    runApp(const PennyApp());
    return;
  }


  // replace these placeholder options with DefaultFirebaseOptions.currentPlatform.
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      // Fake, but must look like a real key (A + 38 chars) or Functions fails on Android.
      apiKey: 'AIzaSyDemoKeyForEmulatorOnly00000000000',
      appId: '1:000000000000:android:0000000000000000',
      messagingSenderId: '000000000000',
      projectId: 'demo-penny-ai',
      storageBucket: 'demo-penny-ai.appspot.com',
    ),
  );

  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);

  if (kDebugMode) {
    await EmulatorConfig.connect();
  }

  runApp(const PennyApp());
}
