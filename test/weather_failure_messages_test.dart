import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

void main() {
  test('todos los motivos de error del clima tienen un mensaje no vacío', () {
    for (final reason in WeatherFailureReason.values) {
      expect(WeatherMessages.forReason(reason).trim(), isNotEmpty);
    }
  });

  test('el motivo de red conserva su mensaje estable', () {
    expect(
      WeatherMessages.forReason(WeatherFailureReason.network),
      WeatherMessages.network,
    );
    expect(
      WeatherMessages.forReason(WeatherFailureReason.timeout),
      WeatherMessages.timeout,
    );
  });

  test('WeatherException formatea el motivo y el mensaje en toString', () {
    const exception = WeatherException(
      WeatherFailureReason.server,
      WeatherMessages.server,
    );

    expect(exception.toString(), contains('server'));
    expect(exception.toString(), contains(WeatherMessages.server));
  });
}
