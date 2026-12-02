import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'firebase_options.dart';
import 'services/ai_service.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only initialise Firebase when the backend flag is on AND a real config is
  // present. In demo mode the app skips Firebase entirely so it runs with
  // zero setup. See FIREBASE_SETUP.md to enable.
  if (AppConstants.useFirebaseBackend) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>(create: (_) => AuthService()),
        ChangeNotifierProvider<FirestoreService>(
            create: (_) => FirestoreService()),
        ChangeNotifierProvider<StorageService>(create: (_) => StorageService()),
        Provider<AiService>(create: (_) => AiService()),
      ],
      child: const NexoraApp(),
    ),
  );
}
