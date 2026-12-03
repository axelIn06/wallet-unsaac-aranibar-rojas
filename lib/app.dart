import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_bloc.dart';
import 'navigation/wallet_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/firebase_status.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/theme_preferences.dart';
import 'features/wallet/domain/repositories/wallet_repository.dart';

class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    required this.preferences,
    required this.initialMode,
    required this.createWalletRepository,
    required this.authRepository,
  });

  final FirebaseStatus firebaseStatus;
  final ThemePreferences preferences;
  final ThemeMode initialMode;
  final WalletRepository Function() createWalletRepository;
  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<AuthRepository>.value(
        value: authRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => ThemeCubit(preferences, initialMode)),
            BlocProvider(
              lazy: false,
              create: (context) =>
                  AuthBloc(context.read<AuthRepository>())
                    ..add(const AuthStarted()),
            ),
          ],
          child: WalletRouter(app: this),
        ),
      );
}
