import 'package:cloud_firestore/cloud_firestore.dart';
import 'features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/config/firebase_status.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/data/in_memory_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/firebase_bootstrap.dart';
import 'core/theme/theme_preferences.dart';
import 'features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'features/weather/data/weather_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const emulator = bool.fromEnvironment('AUTH_EMULATOR');
  final firebaseStatus = emulator
      ? FirebaseStatus.connected
      : await FirebaseBootstrap.initialize();
  final sharedPrefs = await SharedPreferences.getInstance();
  final preferences = ThemePreferences(sharedPrefs);
  const evidenceMode = bool.fromEnvironment('DEMO_ERROR');
  final isFirebase = emulator || firebaseStatus == FirebaseStatus.connected;
  if (firebaseStatus == FirebaseStatus.error && !emulator) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'No se pudo inicializar Firebase. Revisa la configuración y reinicia.',
            ),
          ),
        ),
      ),
    );
    return;
  }
  final auth = isFirebase
      ? FirebaseAuth.instanceFor(
          app: emulator
              ? await Firebase.initializeApp(
                  options: const FirebaseOptions(
                    apiKey: 'ADemoProjectApiKey000000000000000000000',
                    appId: '1:1:android:1',
                    messagingSenderId: '1',
                    projectId: 'demo-wallet-unsaac',
                  ),
                )
              : Firebase.app(),
        )
      : null;
  if (emulator) {
    await auth!.useAuthEmulator('localhost', 9099);
  }
  final db = auth == null ? null : FirebaseFirestore.instanceFor(app: auth.app);
  if (emulator) {
    db!.useFirestoreEmulator('10.0.2.2', 8080, automaticHostMapping: false);
  }
  runApp(
    WalletApp(
      firebaseStatus: isFirebase ? FirebaseStatus.connected : firebaseStatus,
      authRepository: auth == null
          ? InMemoryAuthRepository()
          : FirebaseAuthRepository(auth),
      preferences: preferences,
      initialMode: preferences.loadMode(),
      weatherCache: SharedPrefsWeatherCache(sharedPrefs),
      createWalletRepository: () => db != null
          ? FirestoreWalletRepository(db, auth!.currentUser!.uid)
          : InMemoryWalletRepository(
              failFirstLoad: evidenceMode,
              failFirstAdd: const bool.fromEnvironment('DEMO_FALLO_ALTA'),
              latency: evidenceMode
                  ? const Duration(seconds: 10)
                  : const Duration(milliseconds: 650),
            ),
    ),
  );
}
