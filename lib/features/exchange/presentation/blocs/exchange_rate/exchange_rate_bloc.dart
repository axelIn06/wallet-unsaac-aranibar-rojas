import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/exchange/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_state.dart';

class ExchangeRateBloc extends Bloc<ExchangeRateEvent, ExchangeRateState> {
  ExchangeRateBloc({required ExchangeRateRepository repository})
    : _repository = repository,
      super(const ExchangeRateInitial()) {
    on<ExchangeRateRequested>(_onRequested);
    on<ExchangeRateRetryRequested>(_onRequested);
  }

  final ExchangeRateRepository _repository;

  Future<void> _onRequested(
    ExchangeRateEvent event,
    Emitter<ExchangeRateState> emit,
  ) async {
    if (state is ExchangeRateLoading) return;
    emit(const ExchangeRateLoading());
    try {
      final rate = await _repository.fetchLatestRate();
      if (emit.isDone) return;
      emit(ExchangeRateReady(rate));
    } on ExchangeRateException catch (error) {
      if (emit.isDone) return;
      emit(ExchangeRateFailure(error.message, error.reason));
    } on Exception {
      if (emit.isDone) return;
      emit(
        const ExchangeRateFailure(
          ExchangeRateMessages.unknown,
          ExchangeRateFailureReason.unknown,
        ),
      );
    }
  }
}
