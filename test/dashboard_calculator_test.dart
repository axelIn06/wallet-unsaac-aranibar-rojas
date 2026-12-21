import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

Movement _movement(
  String id,
  double amount,
  MovementType type,
  DateTime date,
  String category,
) {
  return Movement(
    id,
    'Movimiento $id',
    category,
    date,
    (amount * 100).round(),
    type,
  );
}

void main() {
  final summary = WalletSummary([
    _movement('1', 1200, MovementType.income, DateTime(2026, 11, 2), 'Trabajo'),
    _movement('2', 450, MovementType.income, DateTime(2026, 11, 3), 'Beca'),
    _movement(
      '3',
      200,
      MovementType.expense,
      DateTime(2026, 11, 4),
      'Educación',
    ),
    _movement(
      '4',
      50,
      MovementType.expense,
      DateTime(2026, 11, 5),
      'Transporte',
    ),
    _movement(
      '5',
      300,
      MovementType.expense,
      DateTime(2026, 12, 1),
      'Educación',
    ),
  ]);

  group('DashboardCalculator', () {
    test('agrega ingresos, egresos y saldo', () {
      final data = DashboardCalculator.build(summary);

      expect(data.income, 1650);
      expect(data.expenses, 550);
      expect(data.balance, 1100);
      expect(data.movementCount, 5);
    });

    test('agrupa por categoría y ordena de mayor a menor', () {
      final data = DashboardCalculator.build(summary);

      expect(data.byCategory.first.category, 'Trabajo');
      expect(data.byCategory.first.total, 1200);
      expect(data.byCategory.first.count, 1);
      expect(data.byCategory.last.category, 'Transporte');
    });

    test('agrupa por mes en orden cronológico', () {
      final data = DashboardCalculator.build(summary);

      expect(data.byMonth, hasLength(2));
      expect(data.byMonth.first.label, 'nov 26');
      expect(data.byMonth.first.income, 1650);
      expect(data.byMonth.first.expenses, 250);
      expect(data.byMonth.last.label, 'dic 26');
      expect(data.byMonth.last.expenses, 300);
    });

    test('filtra por tipo', () {
      final expenses = DashboardCalculator.build(
        summary,
        type: MovementType.expense,
      );

      expect(expenses.income, 0);
      expect(expenses.expenses, 550);
      expect(expenses.movementCount, 3);
    });

    test('filtra por rango de fechas', () {
      final november = DashboardCalculator.build(
        summary,
        from: DateTime(2026, 11, 1),
        to: DateTime(2026, 11, 30, 23, 59),
      );

      expect(november.movementCount, 4);
      expect(november.expenses, 250);
    });

    test('un resumen vacío produce un panel vacío', () {
      final data = DashboardCalculator.build(WalletSummary(const []));

      expect(data.isEmpty, isTrue);
      expect(data.byCategory, isEmpty);
      expect(data.byMonth, isEmpty);
      expect(data.dailyBalances, isEmpty);
      expect(data.expenseComparison, isNull);
    });

    test('calcula la serie diaria de saldo acumulado en orden cronológico', () {
      final data = DashboardCalculator.build(summary);

      expect(data.dailyBalances, hasLength(5));
      expect(data.dailyBalances[0].balance, 1200);
      expect(data.dailyBalances[1].balance, 1650);
      expect(data.dailyBalances[2].balance, 1450);
      expect(data.dailyBalances[3].balance, 1400);
      expect(data.dailyBalances[4].balance, 1100);
    });

    test('calcula variación porcentual de egresos y evita división por cero', () {
      final data = DashboardCalculator.build(summary);
      expect(data.expenseComparison, isNotNull);
      expect(data.expenseComparison!.previousExpenses, 250);
      expect(data.expenseComparison!.currentExpenses, 300);
      expect(data.expenseComparison!.changePercent, closeTo(20.0, 0.01));

      final zeroBase = WalletSummary([
        _movement('a', 500, MovementType.income, DateTime(2026, 10, 5), 'Beca'),
        _movement('b', 80, MovementType.expense, DateTime(2026, 11, 5), 'Comida'),
      ]);
      final zeroComp = DashboardCalculator.build(zeroBase).expenseComparison;
      expect(zeroComp, isNotNull);
      expect(zeroComp!.hasBaseline, isFalse);
      expect(zeroComp.changePercent, isNull);
    });

    test('exporta resumen a CSV sin datos sensibles', () {
      final data = DashboardCalculator.build(summary);
      final csv = DashboardCsvExporter.toCsv(data);
      final lines = csv.split('\n');

      expect(lines.first, 'categoria,movimientos,total_soles');
      expect(lines[1], 'Trabajo,1,1200.00');
      expect(csv, contains('Educación,2,500.00'));
      expect(csv, isNot(contains('Movimiento')));
    });
  });
}
