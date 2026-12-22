import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/utils/money.dart';
import 'package:wallet_unsaac/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/bloc/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/bloc/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/bloc/movements_state.dart';

String _formatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

/// Panel con indicadores, filtros, gráfico circular por categoría, barras por
/// mes, línea de saldo acumulado, comparación mensual y exportación CSV.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardFilter _filter = const DashboardFilter();
  WalletSummary? _lastSummary;
  DashboardFilter? _lastFilter;
  DashboardData? _cachedData;

  DashboardData _dashboardFor(WalletSummary summary) {
    if (_cachedData != null &&
        _lastSummary == summary &&
        _lastFilter == _filter) {
      return _cachedData!;
    }
    final computed = DashboardCalculator.build(
      summary,
      type: _filter.type,
      from: _filter.from,
      to: _filter.to,
    );
    _lastSummary = summary;
    _lastFilter = _filter;
    _cachedData = computed;
    return computed;
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _filter.from != null && _filter.to != null
          ? DateTimeRange(start: _filter.from!, end: _filter.to!)
          : DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (range == null || !mounted) return;
    setState(() {
      _filter = _filter.copyWith(
        from: DateTime(range.start.year, range.start.month, range.start.day),
        to: DateTime(range.end.year, range.end.month, range.end.day, 23, 59),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Panel',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocBuilder<MovementsBloc, MovementsState>(
        builder: (context, state) {
          return switch (state) {
            MovementsInitial() || MovementsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            MovementsFailure(previous: MovementsReady(:final summary)) =>
              _DashboardView(
                data: _dashboardFor(summary),
                filter: _filter,
                onFilterChanged: (filter) => setState(() => _filter = filter),
                onPickRange: _pickRange,
              ),
            MovementsFailure(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.read<MovementsBloc>().add(
                        const MovementsStarted(),
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            ),
            MovementsReady(:final summary) => _DashboardView(
              data: _dashboardFor(summary),
              filter: _filter,
              onFilterChanged: (filter) => setState(() => _filter = filter),
              onPickRange: _pickRange,
            ),
          };
        },
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({
    required this.data,
    required this.filter,
    required this.onFilterChanged,
    required this.onPickRange,
  });

  final DashboardData data;
  final DashboardFilter filter;
  final ValueChanged<DashboardFilter> onFilterChanged;
  final VoidCallback onPickRange;

  Future<void> _exportCsv(BuildContext context, DashboardData data) async {
    final csv = DashboardCsvExporter.toCsv(data);
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Resumen CSV copiado (${data.byCategory.length} categorías).',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen financiero',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Indicadores y gráficas calculados en el dominio.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              key: const Key('dashboard_export_csv'),
              tooltip: 'Exportar resumen CSV',
              onPressed: data.isEmpty ? null : () => _exportCsv(context, data),
              icon: const Icon(Icons.download_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              key: const Key('dashboard_filter_all'),
              label: const Text('Todos'),
              selected: filter.type == null,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(clearType: true)),
            ),
            ChoiceChip(
              key: const Key('dashboard_filter_income'),
              label: const Text('Ingresos'),
              selected: filter.type == MovementType.income,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(type: MovementType.income)),
            ),
            ChoiceChip(
              key: const Key('dashboard_filter_expense'),
              label: const Text('Egresos'),
              selected: filter.type == MovementType.expense,
              onSelected: (_) =>
                  onFilterChanged(filter.copyWith(type: MovementType.expense)),
            ),
            OutlinedButton.icon(
              key: const Key('dashboard_date_range'),
              onPressed: onPickRange,
              icon: const Icon(Icons.date_range_outlined, size: 18),
              label: Text(
                filter.from == null || filter.to == null
                    ? 'Todo el período'
                    : '${_formatShortDate(filter.from!)} - '
                        '${_formatShortDate(filter.to!)}',
              ),
            ),
            if (filter.from != null)
              TextButton(
                key: const Key('dashboard_clear_range'),
                onPressed: () =>
                    onFilterChanged(filter.copyWith(clearRange: true)),
                child: const Text('Quitar fechas'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${data.movementCount} movimientos en el período seleccionado',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                label: 'Ingresos',
                value: MoneyFormat.soles(data.income),
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Egresos',
                value: MoneyFormat.soles(data.expenses),
                color: scheme.error,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryTile(
                label: 'Saldo',
                value: MoneyFormat.soles(data.balance),
                color: data.balance >= 0 ? scheme.primary : scheme.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ExpenseComparisonCard(comparison: data.expenseComparison),
        const SizedBox(height: 16),
        RepaintBoundary(child: _CategoryChart(data: data)),
        const SizedBox(height: 16),
        RepaintBoundary(child: _MonthlyChart(data: data)),
        const SizedBox(height: 16),
        RepaintBoundary(child: _BalanceLineChart(data: data)),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseComparisonCard extends StatelessWidget {
  const _ExpenseComparisonCard({required this.comparison});

  final ExpenseComparison? comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final comp = comparison;
    if (comp == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.compare_arrows_rounded, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Comparación mensual: se requieren al menos dos meses con movimientos.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final pct = comp.changePercent;
    final IconData icon;
    final Color color;
    final String summaryText;
    if (pct == null) {
      icon = Icons.trending_flat_rounded;
      color = scheme.onSurfaceVariant;
      summaryText =
          'Sin egresos base en ${comp.previousMonthLabel} (${MoneyFormat.soles(comp.currentExpenses)} en ${comp.currentMonthLabel})';
    } else if (pct > 0) {
      icon = Icons.trending_up_rounded;
      color = scheme.error;
      summaryText =
          '+${pct.toStringAsFixed(1)} % en egresos (${comp.currentMonthLabel} vs ${comp.previousMonthLabel})';
    } else if (pct < 0) {
      icon = Icons.trending_down_rounded;
      color = scheme.primary;
      summaryText =
          '${pct.toStringAsFixed(1)} % en egresos (${comp.currentMonthLabel} vs ${comp.previousMonthLabel})';
    } else {
      icon = Icons.trending_flat_rounded;
      color = scheme.onSurfaceVariant;
      summaryText =
          '0.0 % de variación en egresos (${comp.currentMonthLabel} vs ${comp.previousMonthLabel})';
    }

    return Card(
      key: const Key('dashboard_month_comparison'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                summaryText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChart extends StatelessWidget {
  const _CategoryChart({required this.data});

  final DashboardData data;

  static const _palette = [
    Color(0xFF7A1F2B),
    Color(0xFFB25B3C),
    Color(0xFF2E7D6B),
    Color(0xFF315C8C),
    Color(0xFF8A6A1F),
    Color(0xFF6B4C7A),
    Color(0xFF4F6B2E),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = data.byCategory.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Distribución por categoría',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Participación de cada categoría en el período.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (data.byCategory.isEmpty || total == 0)
              const _EmptyChart(message: 'No hay datos para estos filtros.')
            else
              Row(
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 36,
                        sections: [
                          for (var i = 0; i < data.byCategory.length; i++)
                            PieChartSectionData(
                              value: data.byCategory[i].total,
                              color: _palette[i % _palette.length],
                              radius: 44,
                              showTitle:
                                  data.byCategory[i].total / total >= 0.08,
                              title:
                                  '${(data.byCategory[i].total / total * 100).round()}%',
                              titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < data.byCategory.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _palette[i % _palette.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    data.byCategory[i].category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  MoneyFormat.soles(data.byCategory[i].total),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxValue = data.byMonth.fold<double>(0, (max, item) {
      final current =
          item.income > item.expenses ? item.income : item.expenses;
      return current > max ? current : max;
    });
    final maxY = maxValue == 0 ? 10.0 : maxValue * 1.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ingresos y egresos por mes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _LegendDot(color: scheme.primary, label: 'Ingresos'),
                const SizedBox(width: 14),
                _LegendDot(color: scheme.error, label: 'Egresos'),
              ],
            ),
            const SizedBox(height: 12),
            if (data.byMonth.isEmpty)
              const _EmptyChart(message: 'No hay datos para estos filtros.')
            else
              SizedBox(
                height: 190,
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: maxY / 4,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: scheme.outlineVariant,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (value, meta) => Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              value.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 9,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= data.byMonth.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                data.byMonth[index].label,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < data.byMonth.length; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: data.byMonth[i].income,
                              color: scheme.primary,
                              width: 10,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            BarChartRodData(
                              toY: data.byMonth[i].expenses,
                              color: scheme.error,
                              width: 10,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BalanceLineChart extends StatelessWidget {
  const _BalanceLineChart({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final points = data.dailyBalances;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Saldo acumulado por día',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Evolución diaria del saldo en el período seleccionado.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (points.isEmpty)
              const _EmptyChart(message: 'No hay datos para estos filtros.')
            else
              SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: scheme.outlineVariant,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (value, meta) => Text(
                            value.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 9,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          reservedSize: 24,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= points.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                points[index].label,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < points.length; i++)
                            FlSpot(i.toDouble(), points[i].balance),
                        ],
                        isCurved: points.length > 2,
                        color: scheme.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: scheme.primary.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
