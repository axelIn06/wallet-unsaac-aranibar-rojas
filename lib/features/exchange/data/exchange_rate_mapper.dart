import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/failures/exchange_rate_failure.dart';

/// Traduce el JSON de ExchangeRate-API Open Access a [ExchangeRate].
abstract final class ExchangeRateMapper {
  static ExchangeRate fromJson(Map<String, dynamic> json) {
    final result = json['result'];
    final baseCode = json['base_code'];
    final rates = json['rates'];
    final updated = json['time_last_update_utc'];
    if (result != 'success' ||
        baseCode is! String ||
        rates is! Map<String, dynamic>) {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.invalidResponse,
        ExchangeRateMessages.invalidResponse,
      );
    }
    final pen = rates['PEN'];
    final eur = rates['EUR'];
    if (pen is! num || eur is! num) {
      throw const ExchangeRateException(
        ExchangeRateFailureReason.invalidResponse,
        ExchangeRateMessages.invalidResponse,
      );
    }
    return ExchangeRate(
      baseCode: baseCode,
      penRate: pen.toDouble(),
      eurRate: eur.toDouble(),
      updatedAtUtc: updated is String ? updated : '',
    );
  }
}
