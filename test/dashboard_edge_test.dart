import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

void main() {
  final onlyIncomeSummary = WalletSummary([
    Movement(
      'm-1',
      'Beca estudiantil',
      'Beca',
      DateTime(2026, 11, 5),
      65000,
      MovementType.income,
    ),
  ]);

  test('un filtro sin coincidencias devuelve un panel vacío', () {
    final data = DashboardCalculator.build(
      onlyIncomeSummary,
      type: MovementType.expense,
    );

    expect(data.isEmpty, isTrue);
    expect(data.balance, 0);
    expect(data.byCategory, isEmpty);
    expect(data.byMonth, isEmpty);
    expect(data.dailyBalances, isEmpty);
    expect(data.expenseComparison, isNull);
  });

  test('calcula saldo negativo cuando los egresos superan los ingresos', () {
    final summary = WalletSummary([
      Movement(
        'm-1',
        'Ingreso menor',
        'Ingresos',
        DateTime(2026, 12, 1),
        8000,
        MovementType.income,
      ),
      Movement(
        'm-2',
        'Alquiler y libros',
        'Estudios',
        DateTime(2026, 12, 2),
        25000,
        MovementType.expense,
      ),
    ]);

    final data = DashboardCalculator.build(summary);

    expect(data.isEmpty, isFalse);
    expect(data.income, closeTo(80.0, 0.001));
    expect(data.expenses, closeTo(250.0, 0.001));
    expect(data.balance, closeTo(-170.0, 0.001));
    expect(data.dailyBalances.last.balance, closeTo(-170.0, 0.001));
  });

  test(
    'comparación mensual evita división por cero si mes previo tiene 0 egresos',
    () {
      final summary = WalletSummary([
        Movement(
          'm-1',
          'Beca noviembre',
          'Beca',
          DateTime(2026, 11, 10),
          50000,
          MovementType.income,
        ),
        Movement(
          'm-2',
          'Libros diciembre',
          'Estudios',
          DateTime(2026, 12, 4),
          12000,
          MovementType.expense,
        ),
      ]);

      final data = DashboardCalculator.build(summary);

      expect(data.expenseComparison, isNotNull);
      expect(data.expenseComparison!.previousExpenses, 0);
      expect(data.expenseComparison!.currentExpenses, closeTo(120.0, 0.001));
      expect(data.expenseComparison!.hasBaseline, isFalse);
      expect(data.expenseComparison!.changePercent, isNull);
    },
  );

  test('exportador CSV escapa comas y nunca expone descripciones privadas', () {
    final summary = WalletSummary([
      Movement(
        'm-1',
        'Pago confidencial con DNI 12345678',
        'Alimentación, cafetería',
        DateTime(2026, 12, 10),
        1550,
        MovementType.expense,
      ),
    ]);

    final csv = DashboardCsvExporter.toCsv(DashboardCalculator.build(summary));

    expect(csv, contains('"Alimentación, cafetería",1,15.50'));
    expect(csv, isNot(contains('DNI')));
    expect(csv, isNot(contains('confidencial')));
  });
}
