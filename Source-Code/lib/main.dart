import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Runs seamlessly with local encrypted/persisted storage if Firebase
    // configuration (google-services.json) is not yet attached.
  }
  runApp(const PollivaApp());
}
