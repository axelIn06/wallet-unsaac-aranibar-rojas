import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_state.dart';

/// Tarjeta de tipo de cambio USD/PEN alimentada por ExchangeRate-API Open Access.
class ExchangeRateCard extends StatelessWidget {
  const ExchangeRateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: BlocBuilder<ExchangeRateBloc, ExchangeRateState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: scheme.tertiaryContainer,
                      child: Icon(
                        Icons.currency_exchange_rounded,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tipo de cambio referencial',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'ExchangeRate-API · USD a PEN y EUR',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                switch (state) {
                  ExchangeRateInitial() => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Consulta el tipo de cambio actual de referencia.',
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        key: const Key('exchange_refresh'),
                        onPressed: () => context.read<ExchangeRateBloc>().add(
                          const ExchangeRateRequested(),
                        ),
                        icon: const Icon(Icons.sync_rounded),
                        label: const Text('Consultar tipo de cambio'),
                      ),
                    ],
                  ),
                  ExchangeRateLoading() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  ExchangeRateReady(:final rate) => _ReadyRate(
                    rate: rate,
                    onRefresh: () => context.read<ExchangeRateBloc>().add(
                      const ExchangeRateRequested(),
                    ),
                  ),
                  ExchangeRateFailure(:final message) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.error_outline_rounded, color: scheme.error),
                          const SizedBox(width: 8),
                          Expanded(child: Text(message)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        key: const Key('exchange_retry'),
                        onPressed: () => context.read<ExchangeRateBloc>().add(
                          const ExchangeRateRetryRequested(),
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReadyRate extends StatelessWidget {
  const _ReadyRate({required this.rate, required this.onRefresh});

  final ExchangeRate rate;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1 ${rate.baseCode} = ${rate.penRate.toStringAsFixed(2)} PEN',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'EUR ${rate.eurRate.toStringAsFixed(2)} · Rates By Exchange Rate API',
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('exchange_refresh'),
          tooltip: 'Actualizar tipo de cambio',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}
