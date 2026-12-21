import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/data/weather_cache.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

import 'helpers/fake_weather_repository.dart';

final Weather _weather = Weather(
  city: 'Cusco',
  temperatureC: 17.8,
  windSpeedKmh: 1.4,
  weatherCode: 51,
  condition: 'Llovizna',
  observedAt: DateTime(2026, 11, 30, 9, 30),
);

void main() {
  group('WeatherBloc', () {
    blocTest<WeatherBloc, WeatherState>(
      'consulta y emite carga y clima',
      build: () => WeatherBloc(repository: FakeWeatherRepository(result: _weather)),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [const WeatherLoading(), WeatherReady(_weather)],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emite error traducido cuando el servicio falla',
      build: () => WeatherBloc(
        repository: FakeWeatherRepository(
          error: const WeatherException(
            WeatherFailureReason.timeout,
            WeatherMessages.timeout,
          ),
        ),
      ),
      act: (bloc) => bloc.add(const WeatherRequested()),
      expect: () => [
        const WeatherLoading(),
        const WeatherFailure(
          WeatherMessages.timeout,
          WeatherFailureReason.timeout,
        ),
      ],
    );

    test('conserva la última lectura válida en caché ante una falla posterior', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = SharedPrefsWeatherCache(prefs);
      final repository = FakeWeatherRepository(result: _weather);
      final bloc = WeatherBloc(repository: repository, cache: cache);

      bloc.add(const WeatherRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([const WeatherLoading(), WeatherReady(_weather)]),
      );
      expect(cache.load(), _weather);

      repository.error = const WeatherException(
        WeatherFailureReason.network,
        WeatherMessages.network,
      );
      bloc.add(const WeatherRetryRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          const WeatherLoading(),
          WeatherFailure(
            WeatherMessages.network,
            WeatherFailureReason.network,
            cachedWeather: _weather,
          ),
        ]),
      );
      await bloc.close();
    });
  });
}
