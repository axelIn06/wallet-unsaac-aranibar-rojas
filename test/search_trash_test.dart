import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'auth/auth_widget_test.dart' show openWallet;
import 'auth/support.dart';
import 'package:wallet_unsaac/features/auth/data/in_memory_auth_repository.dart';

void main() {
  testWidgets(
    'Búsqueda, lista vacía y restauración con el mismo identificador',
    (t) async {
      t.view.physicalSize = const Size(425, 850);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = FakeAuthRepository();
      await repo.signIn(
        InMemoryAuthRepository.demoEmail,
        InMemoryAuthRepository.demoPassword,
      );
      await openWallet(t, repo);
      final router = GoRouter.of(t.element(find.byType(Scaffold).last));
      router.go('/home');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Nuevo movimiento'));
      await t.pumpAndSettle();
      await t.tap(find.text('Guardar'));
      await t.pumpAndSettle();
      expect(find.text('Escribe un título'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).at(0), 'Cuaderno');
      await t.enterText(find.byType(TextFormField).at(1), '12,50');
      await t.enterText(find.byType(TextFormField).at(2), 'Estudios');
      await t.tap(find.text('Guardar'));
      await t.pumpAndSettle();
      expect(find.text('Movimientos · 8'), findsOneWidget);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'internet');
      await t.pumpAndSettle();
      expect(find.text('Movimientos · 1'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'sin-coincidencias');
      await t.pumpAndSettle();
      expect(find.text('Sin movimientos para mostrar.'), findsOneWidget);
      await t.enterText(find.byType(TextField).first, 'internet');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Acciones de Plan de internet'));
      await t.pumpAndSettle();
      await t.tap(find.text('Eliminar'));
      await t.pumpAndSettle();
      expect(find.text('¿Mover a la papelera?'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await t.pumpAndSettle();
      expect(find.text('Sin movimientos para mostrar.'), findsOneWidget);
      router.go('/trash');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Restaurar'));
      await t.pumpAndSettle();
      expect(find.text('La papelera está vacía.'), findsOneWidget);
      router.go('/home');
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('tx-001')), findsOneWidget);
    },
  );
}
