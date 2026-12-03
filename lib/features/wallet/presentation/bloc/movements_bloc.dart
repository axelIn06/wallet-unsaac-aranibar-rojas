import 'dart:async';
import '../../domain/entities/movement.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/repositories/wallet_repository.dart';
import 'movements_event.dart';
import 'movements_state.dart';

class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc(this.repository) : super(const MovementsInitial()) {
    on<SummaryReceived>((event, emit) {
      if (!_writing) {
        emit(
          (state.content ?? MovementsReady(event.summary)).copyWith(
            summary: event.summary,
            isSaving: false,
          ),
        );
      }
    });
    on<WatchFailed>(
      (_, emit) => emit(
        MovementsFailure('No se pudo escuchar el historial.', state.content),
      ),
    );
    on<MovementRestored>(
      (event, emit) => _enqueue(
        () => _apply(
          emit,
          () => repository.restore(event.id),
          'restaurar el movimiento',
        ),
      ),
    );
    on<MovementsStarted>(
      (event, emit) => _enqueue(() async {
        emit(const MovementsLoading());
        await _apply(emit, repository.fetchSummary, 'cargar los movimientos');
        if (_watch == null && state is MovementsReady && !isClosed) {
          _watch = repository.watchSummary().listen(
            (summary) {
              if (!isClosed && !_writing) add(SummaryReceived(summary));
            },
            onDone: () => _watch = null,
            onError: (Object error) {
              if (!isClosed) add(const WatchFailed());
            },
          );
        }
      }),
    );
    on<MovementAdded>(
      (event, emit) => _enqueue(
        () => _apply(
          emit,
          () => repository.addMovement(event.movement),
          'registrar el movimiento',
          optimistic: event.movement,
        ),
      ),
    );
    on<MovementsFilterChanged>(
      (event, emit) => _enqueue(() async {
        final current = state;
        if (current is MovementsReady) {
          emit(current.copyWith(filter: event.filter));
        }
      }),
    );
    on<MovementUpdated>(
      (event, emit) => _enqueue(
        () => _apply(
          emit,
          () => repository.updateMovement(event.movement),
          'editar el movimiento',
        ),
      ),
    );
    on<MovementRemoved>(
      (event, emit) => _enqueue(
        () => _apply(
          emit,
          () => repository.removeMovement(event.id),
          'eliminar el movimiento',
        ),
      ),
    );
    on<MovementsCleared>(
      (event, emit) => _enqueue(
        () => _apply(emit, repository.clearMovements, 'vaciar el historial'),
      ),
    );
  }
  final WalletRepository repository;
  // Una sola cola conserva el orden incluso entre tipos de evento distintos.
  Future<void> _pending = Future.value();
  Future<void> _enqueue(Future<void> Function() action) =>
      _pending = _pending.then((_) => action());

  Future<void> _apply(
    Emitter<MovementsState> emit,
    Future<WalletSummary> Function() action,
    String operation, {
    Movement? optimistic,
  }) async {
    final previous = state.content;
    _writing = true;
    if (optimistic != null && previous != null) {
      final rows = previous.summary.movements;
      final proposed = rows.any((m) => m.id == optimistic.id)
          ? previous.summary
          : WalletSummary([optimistic, ...rows]);
      emit(previous.copyWith(summary: proposed, isSaving: true));
    }
    try {
      final summary = await action();
      if (!emit.isDone) {
        emit(
          MovementsReady(
            summary,
            filter: previous?.filter ?? MovementFilter.all,
          ),
        );
      }
    } catch (_) {
      if (!emit.isDone) {
        emit(
          MovementsFailure(
            'No se pudo $operation.',
            previous is MovementsReady
                ? previous.copyWith(isSaving: false)
                : null,
          ),
        );
      }
    } finally {
      _writing = false;
    }
  }

  bool _writing = false;
  StreamSubscription<WalletSummary>? _watch;
  @override
  Future<void> close() async {
    await _watch?.cancel();
    await super.close();
  }
}
