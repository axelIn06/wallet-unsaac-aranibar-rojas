import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_bloc.dart';
import 'features/exchange/data/repositories/open_er_exchange_rate_repository.dart';
import 'features/exchange/domain/repositories/exchange_rate_repository.dart';
import 'features/exchange/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'features/weather/data/weather_cache.dart';
import 'features/weather/domain/repositories/weather_repository.dart';
import 'features/weather/presentation/blocs/weather/weather_bloc.dart';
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
    this.weatherRepository,
    this.weatherCache,
    this.exchangeRateRepository,
  });

  final FirebaseStatus firebaseStatus;
  final ThemePreferences preferences;
  final ThemeMode initialMode;
  final WalletRepository Function() createWalletRepository;
  final AuthRepository authRepository;
  final WeatherRepository? weatherRepository;
  final WeatherCache? weatherCache;
  final ExchangeRateRepository? exchangeRateRepository;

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
            BlocProvider<WeatherBloc>(
              create: (_) => WeatherBloc(
                repository: weatherRepository ?? OpenMeteoWeatherRepository(),
                cache: weatherCache,
              ),
            ),
            BlocProvider<ExchangeRateBloc>(
              create: (_) => ExchangeRateBloc(
                repository:
                    exchangeRateRepository ?? OpenErExchangeRateRepository(),
              ),
            ),
          ],
          child: WalletRouter(app: this),
        ),
      );
}
