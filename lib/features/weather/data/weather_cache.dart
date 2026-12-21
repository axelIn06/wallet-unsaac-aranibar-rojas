import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

/// Caché ligera para la última lectura válida de clima.
///
/// Solo almacena datos públicos del clima (temperatura, viento, código WMO y
/// fecha de observación). Nunca almacena claves de API ni cabeceras sensibles.
abstract interface class WeatherCache {
  Weather? load();
  Future<void> save(Weather weather);
}

class InMemoryWeatherCache implements WeatherCache {
  Weather? _last;

  @override
  Weather? load() => _last;

  @override
  Future<void> save(Weather weather) async {
    _last = weather;
  }
}

class SharedPrefsWeatherCache implements WeatherCache {
  SharedPrefsWeatherCache(this._prefs);

  static const _storageKey = 'wallet_unsaac_weather_cache_v1';
  final SharedPreferences _prefs;

  @override
  Weather? load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return null;
      return Weather(
        city: map['city'] as String,
        temperatureC: (map['temperatureC'] as num).toDouble(),
        windSpeedKmh: (map['windSpeedKmh'] as num).toDouble(),
        weatherCode: (map['weatherCode'] as num).toInt(),
        condition: map['condition'] as String,
        observedAt: DateTime.parse(map['observedAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Weather weather) async {
    final payload = jsonEncode({
      'city': weather.city,
      'temperatureC': weather.temperatureC,
      'windSpeedKmh': weather.windSpeedKmh,
      'weatherCode': weather.weatherCode,
      'condition': weather.condition,
      'observedAt': weather.observedAt.toIso8601String(),
    });
    await _prefs.setString(_storageKey, payload);
  }
}
