import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'auth/auth_widget_test.dart' show openWallet;
import 'auth/support.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';

void main() {
  Future<(GoRouter, FakeAuthRepository)> open(
    WidgetTester t, {
    bool signed = true,
  }) async {
    final repo = FakeAuthRepository();
    if (signed) {
      await repo.signIn(
        InMemoryAuthRepository.demoEmail,
        InMemoryAuthRepository.demoPassword,
      );
    }
    await openWallet(t, repo);
    return (GoRouter.of(t.element(find.byType(Scaffold).last)), repo);
  }

  for (final entry in <(bool, String, String)>[
    (false, '/home', '/login'),
    (true, '/login', '/home'),
    (false, '/movement/tx-001', '/login'),
    (true, '/movement/tx-001', '/movement/tx-001'),
    (true, '/missing', '/missing'),
    (true, '/settings/invalid', '/settings/invalid'),
  ]) {
    testWidgets('Ruta ${entry.$2}, sesión ${entry.$1}', (t) async {
      final (r, _) = await open(t, signed: entry.$1);
      r.go(entry.$2);
      await t.pumpAndSettle();
      expect(r.routerDelegate.currentConfiguration.uri.path, entry.$3);
      if (entry.$2 == '/missing') {
        expect(find.text('Ruta no encontrada'), findsOneWidget);
      }
      if (entry.$2.endsWith('invalid')) {
        expect(find.text('Sección desconocida'), findsOneWidget);
      }
      if (entry.$3.startsWith('/movement')) {
        expect(find.text('Plan de internet'), findsOneWidget);
      }
    });
  }
  testWidgets('Cierre desde el perfil', (t) async {
    final (r, _) = await open(t);
    r.go('/profile');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Cuenta de estudiante@unsaac.edu.pe'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cerrar sesión'));
    await t.pumpAndSettle();
    await t.tap(find.text('Salir'));
    await t.pumpAndSettle();
    expect(r.routerDelegate.currentConfiguration.uri.path, '/login');
  });
  testWidgets('Expiración en perfil', (t) async {
    final (r, repo) = await open(t);
    r.go('/profile');
    await t.pumpAndSettle();
    await repo.expire();
    await t.pumpAndSettle();
    expect(find.text('Tu sesión expiró.'), findsOneWidget);
    expect(r.routerDelegate.currentConfiguration.uri.path, '/login');
  });
  testWidgets('Las ramas conservan la sección elegida', (t) async {
    final (r, _) = await open(t);
    r.go('/settings');
    await t.pumpAndSettle();
    await t.tap(find.text('Apariencia'));
    await t.pumpAndSettle();
    await t.tap(find.text('Perfil').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Ajustes').last);
    await t.pumpAndSettle();
    expect(
      r.routerDelegate.currentConfiguration.uri.path,
      '/settings/apariencia',
    );
  });
}
