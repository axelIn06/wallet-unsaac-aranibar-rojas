import 'package:equatable/equatable.dart';

sealed class ExchangeRateEvent extends Equatable {
  const ExchangeRateEvent();

  @override
  List<Object?> get props => const [];
}

final class ExchangeRateRequested extends ExchangeRateEvent {
  const ExchangeRateRequested();
}

final class ExchangeRateRetryRequested extends ExchangeRateEvent {
  const ExchangeRateRetryRequested();
}
