import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/wallet/presentation/pages/trash_page.dart';
import '../features/wallet/presentation/pages/ledger_page.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../app.dart';
import '../core/config/firebase_status.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../core/utils/money.dart';
import '../features/auth/presentation/account_menu.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/auth_form.dart';
import '../features/wallet/domain/repositories/wallet_repository.dart';
import '../features/wallet/presentation/bloc/movements_bloc.dart';
import '../features/wallet/presentation/bloc/movements_state.dart';
import '../features/wallet/presentation/bloc/movements_event.dart';
import '../features/wallet/presentation/pages/wallet_home_page.dart';
import '../features/wallet/presentation/cubits/privacy_cubit.dart';

class WalletRouter extends StatefulWidget {
  const WalletRouter({super.key, required this.app});
  final WalletApp app;
  @override
  State<WalletRouter> createState() => _WalletRouterState();
}

class _WalletRouterState extends State<WalletRouter>
    with WidgetsBindingObserver {
  final refresh = _RouterRefresh();
  late final StreamSubscription<AuthState> subscription;
  late final GoRouter router;
  String? pending;
  AuthBloc get auth => context.read<AuthBloc>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    subscription = auth.stream.listen((_) => refresh.changed());
    router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: refresh,
      redirect: (_, s) {
        final path = s.uri.path;
        final state = auth.state;
        if (s.error != null) return null;
        final public = path == '/login' || path == '/register';
        if (state is AuthInitial ||
            (state is AuthLoading &&
                auth.repository.currentUser == null &&
                !public)) {
          if (path != '/splash') {
            pending = path;
            return '/splash';
          }
          return null;
        }
        if (state is AuthLoading) return null;
        if (state is AuthUnauthenticated) {
          pending = null;
          return public ? null : '/login';
        }
        if (public || path == '/splash') {
          final target = pending;
          pending = null;
          return target != null && target != '/login' && target != '/register'
              ? target
              : '/home';
        }
        return null;
      },
      errorBuilder: (c, s) => _page(
        'Ruta no encontrada',
        TextButton(
          onPressed: () => c.go('/home'),
          child: const Text('Ir al inicio'),
        ),
      ),
      routes: [
        GoRoute(path:'/trash',builder:(_,_)=>const TrashPage()),
        GoRoute(
          path: '/splash',
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
        for (final route in ['login', 'register'])
          GoRoute(
            name: route,
            path: '/$route',
            builder: (_, _) => AuthForm(
              key: ValueKey(route),
              local: widget.app.firebaseStatus == FirebaseStatus.notConfigured,
              register: route == 'register',
            ),
          ),
        GoRoute(
          name: 'movement',
          path: '/movement/:id',
          builder: (c, s) => _Detail(s.pathParameters['id']!),
        ),
        StatefulShellRoute.indexedStack(
          builder: (c, s, shell) => Scaffold(
            body: shell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.wallet),
                  label: 'Inicio',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Panel',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person),
                  label: 'Perfil',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings),
                  label: 'Ajustes',
                ),
              ],
            ),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (c, s) {
                    final user = c.watch<AuthBloc>().repository.currentUser;
                    return user == null
                        ? const SizedBox.shrink()
                        : WalletHomePage(
                            firebaseStatus: widget.app.firebaseStatus,
                            user: user,
                          );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: 'dashboard',
                  path: '/dashboard',
                  builder: (c, s) => const DashboardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (c, s) {
                    final user = c.watch<AuthBloc>().repository.currentUser;
                    return _page(
                      'Mi perfil',
                      user == null
                          ? const SizedBox.shrink()
                          : ListTile(
                              title: Text(user.label),
                              subtitle: Text(user.email),
                              trailing: AccountMenu(user),
                            ),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (c, s) => _page(
                    'Ajustes de cuenta',
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Libro de movimientos'),
                          onTap: () => c.go('/settings/libro'),
                        ),
                        ListTile(
                          title: const Text('Apariencia'),
                          onTap: () => c.goNamed(
                            'section',
                            pathParameters: {'section': 'apariencia'},
                          ),
                        ),
                      ],
                    ),
                  ),
                  routes: [
                    GoRoute(
                      name: 'section',
                      path: ':section',
                      builder: (c, s) => s.pathParameters['section'] == 'libro'
                          ? const LedgerPage()
                          : s.pathParameters['section'] == 'apariencia'
                          ? _page(
                              'Apariencia',
                              TextButton(
                                onPressed: () => c.read<ThemeCubit>().toggle(),
                                child: const Text('Cambiar tema'),
                              ),
                            )
                          : _page(
                              'Sección desconocida',
                              Text(s.pathParameters['section']!),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) auth.add(const AuthResumed());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    subscription.cancel();
    router.dispose();
    refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    return MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light(theme.seedColor),
      darkTheme: AppTheme.dark(theme.seedColor),
      themeMode: theme.mode,
      debugShowCheckedModeBanner: false,
      builder: (c, child) => BlocListener<AuthBloc, AuthState>(
        listener: (c, state) {
          final msg = switch (state) {
            AuthAuthenticated(:final message) ||
            AuthUnauthenticated(:final message) => message,
            _ => null,
          };
          if (msg != null) {
            final messenger = ScaffoldMessenger.of(c);
            messenger.clearSnackBars();
            messenger.showSnackBar(
              SnackBar(
                content: Text(msg),
                action: msg == AuthBloc.expired
                    ? SnackBarAction(
                        label: 'Volver a iniciar sesión',
                        onPressed: () => router.go('/login'),
                      )
                    : null,
              ),
            );
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (c, s) {
            final user = auth.repository.currentUser;
            if (user == null) return child!;
            return RepositoryProvider<WalletRepository>(
              key: ValueKey(user.uid),
              create: (_) => widget.app.createWalletRepository(),
              child: MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => PrivacyCubit()),
                  BlocProvider(
                    create: (c) =>
                        MovementsBloc(c.read<WalletRepository>())
                          ..add(const MovementsStarted()),
                  ),
                ],
                child: child!,
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget _page(String title, Widget body) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: Center(child: body),
);

class _Detail extends StatelessWidget {
  const _Detail(this.id);
  final String id;
  @override
  Widget build(BuildContext context) {
    if (context.watch<AuthBloc>().repository.currentUser == null) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<MovementsBloc, MovementsState>(
      builder: (c, s) {
        final item = s.content?.summary.movements
            .where((m) => m.id == id)
            .firstOrNull;
        return _page(
          'Detalle del movimiento',
          s is MovementsLoading || s is MovementsInitial
              ? const CircularProgressIndicator()
              : item == null
              ? const Text('Movimiento no encontrado')
              : ListTile(
                  title: Text(item.description),
                  subtitle: Text('${item.category} · $id'),
                  trailing: Text(MoneyFormat.cents(item.cents)),
                ),
        );
      },
    );
  }
}

class _RouterRefresh extends ChangeNotifier {
  void changed() => notifyListeners();
}
