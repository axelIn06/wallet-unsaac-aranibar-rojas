import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/failures/exchange_rate_failure.dart';

sealed class ExchangeRateState extends Equatable {
  const ExchangeRateState();

  @override
  List<Object?> get props => const [];
}

final class ExchangeRateInitial extends ExchangeRateState {
  const ExchangeRateInitial();
}

final class ExchangeRateLoading extends ExchangeRateState {
  const ExchangeRateLoading();
}

final class ExchangeRateReady extends ExchangeRateState {
  const ExchangeRateReady(this.rate);

  final ExchangeRate rate;

  @override
  List<Object?> get props => [rate];
}

final class ExchangeRateFailure extends ExchangeRateState {
  const ExchangeRateFailure(this.message, this.reason);

  final String message;
  final ExchangeRateFailureReason reason;

  @override
  List<Object?> get props => [message, reason];
}
