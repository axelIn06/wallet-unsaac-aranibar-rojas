import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.result, this.error});

  Weather? result;
  WeatherException? error;
  int calls = 0;

  @override
  Future<Weather> fetchCurrentWeather() async {
    calls++;
    if (error != null) throw error!;
    return result!;
  }
}
