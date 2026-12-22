import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

List<Movement> _generateMovements(int count) {
  const categories = [
    'Alimentación',
    'Transporte',
    'Estudios',
    'Salud',
    'Ocio',
    'Beca',
    'Servicios',
  ];
  final start = DateTime(2025, 1, 1);
  return List<Movement>.generate(count, (i) {
    final isIncome = i % 5 == 0;
    return Movement(
      'bench-$i',
      'Movimiento #$i',
      categories[i % categories.length],
      start.add(Duration(days: i % 365)),
      500 + (i % 40) * 250,
      isIncome ? MovementType.income : MovementType.expense,
    );
  });
}

DashboardData _buildInIsolate(WalletSummary summary) =>
    DashboardCalculator.build(summary);

void main() {
  test(
    'Reto 2: benchmark de DashboardCalculator con 1 000 y 10 000 movimientos',
    () async {
      for (final count in [1000, 10000]) {
        final summary = WalletSummary(_generateMovements(count));

        // Warm-up para evitar ruido del JIT en la primera invocación.
        final warmup = DashboardCalculator.build(summary);
        expect(warmup.movementCount, count);

        const runs = 10;
        final syncWatch = Stopwatch()..start();
        late DashboardData syncResult;
        for (var i = 0; i < runs; i++) {
          syncResult = DashboardCalculator.build(summary);
        }
        syncWatch.stop();
        final avgSyncMs = syncWatch.elapsedMicroseconds / (runs * 1000.0);

        final computeWatch = Stopwatch()..start();
        final isolateResult = await compute(_buildInIsolate, summary);
        computeWatch.stop();
        final computeMs = computeWatch.elapsedMicroseconds / 1000.0;

        expect(isolateResult, equals(syncResult));
        expect(syncResult.byCategory, isNotEmpty);
        expect(syncResult.byMonth, isNotEmpty);

        debugPrint(
          '[BENCHMARK] N=$count | sync_avg=${avgSyncMs.toStringAsFixed(3)} ms '
          '| compute_1run=${computeMs.toStringAsFixed(3)} ms '
          '| categories=${syncResult.byCategory.length} '
          '| months=${syncResult.byMonth.length}',
        );
      }
    },
  );
}
