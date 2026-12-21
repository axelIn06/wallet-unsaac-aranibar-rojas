import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/weather/data/weather_cache.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_state.dart';

/// Bloc que gobierna la consulta del clima externo.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc({required WeatherRepository repository, WeatherCache? cache})
    : _repository = repository,
      _cache = cache ?? InMemoryWeatherCache(),
      super(const WeatherInitial()) {
    on<WeatherRequested>(_onRequested);
    on<WeatherRetryRequested>(_onRequested);
  }

  final WeatherRepository _repository;
  final WeatherCache _cache;

  Future<void> _onRequested(
    WeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    if (state is WeatherLoading) return;
    emit(const WeatherLoading());
    try {
      final weather = await _repository.fetchCurrentWeather();
      await _cache.save(weather);
      if (emit.isDone) return;
      emit(WeatherReady(weather));
    } on WeatherException catch (error) {
      if (emit.isDone) return;
      emit(
        WeatherFailure(
          error.message,
          error.reason,
          cachedWeather: _cache.load(),
        ),
      );
    } on Exception {
      if (emit.isDone) return;
      emit(
        WeatherFailure(
          WeatherMessages.unknown,
          WeatherFailureReason.unknown,
          cachedWeather: _cache.load(),
        ),
      );
    }
  }
}
