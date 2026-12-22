import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

class _DeterministicWeatherRepository implements WeatherRepository {
  @override
  Future<Weather> fetchCurrentWeather() async => Weather(
    city: 'Cusco',
    temperatureC: 17.5,
    windSpeedKmh: 5.2,
    weatherCode: 2,
    condition: 'Parcialmente nublado',
    observedAt: DateTime(2026, 12, 14, 16, 0),
  );
}

class _DeterministicExchangeRateRepository implements ExchangeRateRepository {
  @override
  Future<ExchangeRate> fetchLatestRate() async => const ExchangeRate(
    baseCode: 'USD',
    penRate: 3.74,
    eurRate: 0.92,
    updatedAtUtc: 'Mon, 14 Dec 2026 16:00:00 +0000',
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('flujo crítico de acceso, billetera y panel con gráficas', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      WalletApp(
        firebaseStatus: FirebaseStatus.notConfigured,
        preferences: ThemePreferences(prefs),
        initialMode: ThemeMode.light,
        authRepository: InMemoryAuthRepository(),
        createWalletRepository: () =>
            InMemoryWalletRepository(latency: Duration.zero),
        weatherRepository: _DeterministicWeatherRepository(),
        exchangeRateRepository: _DeterministicExchangeRateRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      InMemoryAuthRepository.demoEmail,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      InMemoryAuthRepository.demoPassword,
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Saldo disponible'), findsOneWidget);

    await tester.tap(find.text('Panel').last);
    await tester.pumpAndSettle();

    expect(find.text('Resumen financiero'), findsOneWidget);
    expect(find.text('Distribución por categoría'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Ingresos y egresos por mes'),
      250,
      scrollable: scrollable,
    );
    expect(find.text('Ingresos y egresos por mes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Saldo acumulado por día'),
      250,
      scrollable: scrollable,
    );
    expect(find.text('Saldo acumulado por día'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('dashboard_filter_expense')),
      -250,
      scrollable: scrollable,
    );
    await tester.tap(find.byKey(const Key('dashboard_filter_expense')));
    await tester.pumpAndSettle();

    expect(find.text('Distribución por categoría'), findsOneWidget);
  });
}
