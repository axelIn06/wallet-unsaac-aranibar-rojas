import 'package:go_router/go_router.dart';
import '../../../auth/domain/auth_user.dart';
import '../../../auth/presentation/account_menu.dart';
import '../../domain/entities/wallet_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/firebase_status.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_state.dart';
import '../bloc/movements_bloc.dart';
import '../bloc/movements_event.dart';
import '../../domain/entities/movement.dart';
import 'movement_editor.dart';
import '../bloc/movements_state.dart';
import '../cubits/privacy_cubit.dart';

import '../widgets/balance_card.dart';
import '../widgets/firebase_status_card.dart';
import '../widgets/movement_tile.dart';
import '../widgets/seed_color_sheet.dart';
import '../../../exchange/presentation/widgets/exchange_rate_card.dart';
import '../../../weather/presentation/widgets/weather_card.dart';

class WalletHomePage extends StatelessWidget {
  const WalletHomePage({
    super.key,
    required this.firebaseStatus,
    required this.user,
  });

  final AuthUser user;
  final FirebaseStatus firebaseStatus;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Wallet UNSAAC'),
          Text(
            user.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        AccountMenu(user),
        const _ThemeModeButton(),
        IconButton(
          tooltip: 'Elegir color del tema',
          icon: const Icon(Icons.palette_outlined),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => BlocProvider.value(
              value: context.read<ThemeCubit>(),
              child: const SeedColorSheet(),
            ),
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: "Nuevo movimiento",
      onPressed: () async {
        final bloc = context.read<MovementsBloc>();
        final now = DateTime.now();
        final movement = await showDialog<Movement>(
          context: context,
          builder: (_) => MovementEditor(
            Movement(
              now.microsecondsSinceEpoch.toString(),
              "",
              "",
              now,
              0,
              MovementType.expense,
            ),
            isNew: true,
          ),
        );
        if (movement != null && !bloc.isClosed) {
          bloc.add(MovementAdded(movement));
        }
      },
      child: const Icon(Icons.add),
    ),
    body: SafeArea(
      child: BlocConsumer<MovementsBloc, MovementsState>(
        buildWhen: (before, after) =>
            before.content == null || after.content == null,
        listenWhen: (previous, current) =>
            current is MovementsFailure && current != previous,
        listener: (context, state) {
          final failure = state as MovementsFailure;
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(failure.message),
              action: SnackBarAction(
                label: 'Reintentar',
                onPressed: () =>
                    context.read<MovementsBloc>().add(const MovementsStarted()),
              ),
            ),
          );
        },
        builder: (context, state) => switch (state) {
          MovementsInitial() || MovementsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          MovementsFailure(previous: MovementsReady()) => _WalletContent(
            firebaseStatus: firebaseStatus,
          ),
          MovementsFailure(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                TextButton(
                  onPressed: () => context.read<MovementsBloc>().add(
                    const MovementsStarted(),
                  ),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
          MovementsReady() => _WalletContent(firebaseStatus: firebaseStatus),
        },
      ),
    ),
  );
}

class _WalletContent extends StatefulWidget {
  const _WalletContent({required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;
  @override
  State<_WalletContent> createState() => _WalletContentState();
}

class _WalletContentState extends State<_WalletContent> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MovementsBloc>();
    final hide = context.select(
      (PrivacyCubit cubit) => cubit.state.hideBalance,
    );

    return RefreshIndicator(
      onRefresh: () async {
        final refreshed = bloc.stream
            .skipWhile((s) => s is! MovementsLoading)
            .firstWhere((s) => s is MovementsReady || s is MovementsFailure);
        bloc.add(const MovementsStarted());
        await refreshed;
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverList.list(
              children: [
                BlocSelector<MovementsBloc, MovementsState, WalletSummary?>(
                  selector: (s) => s.content?.summary,
                  builder: (context, summary) => summary == null
                      ? const SizedBox.shrink()
                      : BalanceCard(
                          summary: summary,
                          hideBalance: hide,
                          onToggle: context.read<PrivacyCubit>().toggle,
                        ),
                ),
                BlocSelector<MovementsBloc, MovementsState, bool>(
                  selector: (s) => s.content?.isSaving ?? false,
                  builder: (_, saving) => saving
                      ? const LinearProgressIndicator(
                          semanticsLabel: 'Guardando',
                        )
                      : const SizedBox.shrink(),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    for (final type in MovementType.values)
                      TextButton.icon(
                        icon: Icon(
                          type == MovementType.income
                              ? Icons.add
                              : Icons.remove,
                        ),
                        label: Text(
                          type == MovementType.income ? 'Ingreso' : 'Egreso',
                        ),
                        onPressed: () {
                          final now = DateTime.now();
                          bloc.add(
                            MovementAdded(
                              Movement(
                                'local-${now.microsecondsSinceEpoch}',
                                type == MovementType.income
                                    ? 'Ingreso de práctica'
                                    : 'Egreso de práctica',
                                'Práctica',
                                now,
                                1000,
                                type,
                              ),
                            ),
                          );
                        },
                      ),
                    IconButton(
                      tooltip: 'Vaciar historial',
                      icon: const Icon(Icons.delete_sweep_outlined),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('¿Vaciar historial?'),
                            content: const Text(
                              'Se eliminarán todos los movimientos de esta sesión.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancelar'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Vaciar'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true && !bloc.isClosed) {
                          bloc.add(const MovementsCleared());
                        }
                      },
                    ),
                  ],
                ),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Buscar por título o categoría',
                    suffixIcon: IconButton(
                      tooltip: 'Papelera',
                      onPressed: () => context.push('/trash'),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                ),
                BlocBuilder<MovementsBloc, MovementsState>(
                  builder: (_, s) => Wrap(
                    children: [
                      for (final f in MovementFilter.values)
                        ChoiceChip(
                          label: Text(switch (f) {
                            MovementFilter.all => 'Todos',
                            MovementFilter.income => 'Ingresos',
                            MovementFilter.expense => 'Egresos',
                          }),
                          selected: s.content?.filter == f,
                          onSelected: (_) =>
                              bloc.add(MovementsFilterChanged(f)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          BlocBuilder<MovementsBloc, MovementsState>(
            builder: (context, state) {
              final items = (state.content?.visibleMovements ?? [])
                  .where(
                    (m) =>
                        m.description.toLowerCase().contains(query) ||
                        m.category.toLowerCase().contains(query),
                  )
                  .toList();
              return SliverList.builder(
                itemCount: items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ListTile(
                      title: Text('Movimientos · ${items.length}'),
                      subtitle: items.isEmpty
                          ? const Text('Sin movimientos para mostrar.')
                          : null,
                    );
                  }
                  final movement = items[index - 1];
                  return MovementTile(
                    key: ValueKey(movement.id),
                    movement: movement,
                    hideAmount: hide,
                    onDelete: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('¿Mover a la papelera?'),
                          content: Text(movement.description),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true && !bloc.isClosed) {
                        bloc.add(MovementRemoved(movement.id));
                      }
                    },
                    onEdit: () async {
                      final edited = await showDialog<Movement>(
                        context: context,
                        builder: (_) => MovementEditor(movement),
                      );
                      if (edited != null && !bloc.isClosed) {
                        bloc.add(MovementUpdated(edited));
                      }
                    },
                  );
                },
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          const SliverToBoxAdapter(child: WeatherCard()),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          const SliverToBoxAdapter(child: ExchangeRateCard()),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverToBoxAdapter(
            child: FirebaseStatusCard(status: widget.firebaseStatus),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 78)),
        ],
      ),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<ThemeCubit, ThemeState, ThemeMode>(
        selector: (state) => state.mode,
        builder: (context, mode) {
          final (icon, label) = switch (mode) {
            ThemeMode.light => (Icons.light_mode_outlined, 'Claro'),
            ThemeMode.dark => (Icons.dark_mode_outlined, 'Oscuro'),
            ThemeMode.system => (Icons.brightness_auto_outlined, 'Sistema'),
          };
          return IconButton(
            icon: Icon(icon),
            tooltip: 'Tema actual: $label. Cambiar tema',
            onPressed: () async {
              try {
                await context.read<ThemeCubit>().toggle();
              } on StateError {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo guardar el tema.'),
                    ),
                  );
                }
              }
            },
          );
        },
      );
}
