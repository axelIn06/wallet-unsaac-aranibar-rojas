import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Total agregado por categoría para el gráfico circular.
class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
  });

  final String category;
  final double total;
  final int count;

  @override
  List<Object?> get props => [category, total, count];
}

/// Ingresos y egresos de un mes para el gráfico de barras.
class MonthlyTotal extends Equatable {
  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.income,
    required this.expenses,
  });

  final int year;
  final int month;
  final double income;
  final double expenses;

  String get label {
    const names = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'set',
      'oct',
      'nov',
      'dic',
    ];
    return '${names[month - 1]} ${year.toString().substring(2)}';
  }

  @override
  List<Object?> get props => [year, month, income, expenses];
}

/// Punto diario de saldo acumulado para el gráfico de líneas (Reto 1).
class DailyBalancePoint extends Equatable {
  const DailyBalancePoint({
    required this.date,
    required this.balance,
  });

  final DateTime date;
  final double balance;

  String get label {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month';
  }

  @override
  List<Object?> get props => [date, balance];
}

/// Variación porcentual de egresos frente al mes anterior (Reto 2).
class ExpenseComparison extends Equatable {
  const ExpenseComparison({
    required this.currentMonthLabel,
    required this.previousMonthLabel,
    required this.currentExpenses,
    required this.previousExpenses,
    required this.changePercent,
  });

  final String currentMonthLabel;
  final String previousMonthLabel;
  final double currentExpenses;
  final double previousExpenses;

  /// `null` cuando `previousExpenses == 0` para evitar división por cero.
  final double? changePercent;

  bool get hasBaseline => changePercent != null;

  @override
  List<Object?> get props => [
    currentMonthLabel,
    previousMonthLabel,
    currentExpenses,
    previousExpenses,
    changePercent,
  ];
}

/// Resultado del panel: indicadores y series agregadas.
class DashboardData extends Equatable {
  const DashboardData({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.byCategory,
    required this.byMonth,
    required this.dailyBalances,
    required this.movementCount,
    this.expenseComparison,
  });

  final double income;
  final double expenses;
  final double balance;
  final List<CategoryTotal> byCategory;
  final List<MonthlyTotal> byMonth;
  final List<DailyBalancePoint> dailyBalances;
  final ExpenseComparison? expenseComparison;
  final int movementCount;

  bool get isEmpty => movementCount == 0;

  @override
  List<Object?> get props => [
    income,
    expenses,
    balance,
    byCategory,
    byMonth,
    dailyBalances,
    expenseComparison,
    movementCount,
  ];
}

/// Filtros del panel: tipo de movimiento y rango de fechas.
class DashboardFilter extends Equatable {
  const DashboardFilter({this.type, this.from, this.to});

  final MovementType? type;
  final DateTime? from;
  final DateTime? to;

  DashboardFilter copyWith({
    MovementType? type,
    DateTime? from,
    DateTime? to,
    bool clearType = false,
    bool clearRange = false,
  }) {
    return DashboardFilter(
      type: clearType ? null : (type ?? this.type),
      from: clearRange ? null : (from ?? this.from),
      to: clearRange ? null : (to ?? this.to),
    );
  }

  @override
  List<Object?> get props => [type, from, to];
}

/// Calcula el panel en el dominio, sin widgets, `fl_chart` ni Firestore.
abstract final class DashboardCalculator {
  static DashboardData build(
    WalletSummary summary, {
    MovementType? type,
    DateTime? from,
    DateTime? to,
  }) {
    final filtered = summary.movements.where((movement) {
      if (type != null && movement.type != type) return false;
      if (from != null && movement.date.isBefore(from)) return false;
      if (to != null && movement.date.isAfter(to)) return false;
      return true;
    }).toList();

    var income = 0.0;
    var expenses = 0.0;
    final categoryMap = <String, double>{};
    final categoryCount = <String, int>{};
    final monthIncome = <String, double>{};
    final monthExpenses = <String, double>{};
    final monthKeys = <String, (int, int)>{};
    final dailyDelta = <DateTime, double>{};

    for (final movement in filtered) {
      final amount = movement.cents / 100.0;
      final isIncome = movement.type == MovementType.income;
      if (isIncome) {
        income += amount;
      } else {
        expenses += amount;
      }
      categoryMap.update(
        movement.category,
        (value) => value + amount,
        ifAbsent: () => amount,
      );
      categoryCount.update(
        movement.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      final key = '${movement.date.year}-${movement.date.month}';
      monthKeys[key] = (movement.date.year, movement.date.month);
      if (isIncome) {
        monthIncome.update(
          key,
          (value) => value + amount,
          ifAbsent: () => amount,
        );
      } else {
        monthExpenses.update(
          key,
          (value) => value + amount,
          ifAbsent: () => amount,
        );
      }
      final day = DateTime(
        movement.date.year,
        movement.date.month,
        movement.date.day,
      );
      final signed = isIncome ? amount : -amount;
      dailyDelta.update(day, (value) => value + signed, ifAbsent: () => signed);
    }

    final byCategory = categoryMap.entries
        .map(
          (entry) => CategoryTotal(
            category: entry.key,
            total: entry.value,
            count: categoryCount[entry.key] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    final byMonth = monthKeys.entries
        .map(
          (entry) => MonthlyTotal(
            year: entry.value.$1,
            month: entry.value.$2,
            income: monthIncome[entry.key] ?? 0,
            expenses: monthExpenses[entry.key] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) {
        final yearCompare = a.year.compareTo(b.year);
        return yearCompare != 0 ? yearCompare : a.month.compareTo(b.month);
      });

    final sortedDays = dailyDelta.keys.toList()..sort();
    var running = 0.0;
    final dailyBalances = <DailyBalancePoint>[];
    for (final day in sortedDays) {
      running += dailyDelta[day] ?? 0;
      dailyBalances.add(DailyBalancePoint(date: day, balance: running));
    }

    ExpenseComparison? comparison;
    if (byMonth.length >= 2) {
      final previous = byMonth[byMonth.length - 2];
      final current = byMonth.last;
      final changePercent = previous.expenses == 0
          ? null
          : ((current.expenses - previous.expenses) / previous.expenses) * 100;
      comparison = ExpenseComparison(
        currentMonthLabel: current.label,
        previousMonthLabel: previous.label,
        currentExpenses: current.expenses,
        previousExpenses: previous.expenses,
        changePercent: changePercent,
      );
    }

    return DashboardData(
      income: income,
      expenses: expenses,
      balance: income - expenses,
      byCategory: byCategory,
      byMonth: byMonth,
      dailyBalances: dailyBalances,
      expenseComparison: comparison,
      movementCount: filtered.length,
    );
  }
}

/// Exportador CSV del resumen agregado por categoría (Reto 3).
///
/// Solo exporta totales agregados (categoría, conteo y monto). Nunca incluye
/// datos personales (correo, UID, tokens ni descripciones privadas).
abstract final class DashboardCsvExporter {
  static String toCsv(DashboardData data) {
    final buffer = StringBuffer('categoria,movimientos,total_soles\n');
    for (final item in data.byCategory) {
      final escaped = _escape(item.category);
      buffer.writeln('$escaped,${item.count},${item.total.toStringAsFixed(2)}');
    }
    return buffer.toString().trimRight();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
