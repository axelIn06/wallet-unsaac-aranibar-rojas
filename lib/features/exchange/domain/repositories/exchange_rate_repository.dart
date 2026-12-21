import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';

/// Contrato de la segunda fuente REST (tipo de cambio USD/PEN).
abstract interface class ExchangeRateRepository {
  Future<ExchangeRate> fetchLatestRate();
}
