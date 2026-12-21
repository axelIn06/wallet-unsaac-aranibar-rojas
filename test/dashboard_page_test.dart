import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/presentation/bloc/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/bloc/movements_event.dart';

class _EmptyWalletRepository extends InMemoryWalletRepository {
  _EmptyWalletRepository() : super(latency: Duration.zero);

  @override
  Future<WalletSummary> fetchSummary() async => WalletSummary(const []);

  @override
  Stream<WalletSummary> watchSummary() => Stream.value(WalletSummary(const []));

  @override
  Stream<List<Movement>> watchTrash() => Stream.value(const []);
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  InMemoryWalletRepository? repository,
}) async {
  final repo = repository ?? InMemoryWalletRepository(latency: Duration.zero);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<MovementsBloc>(
        create: (_) => MovementsBloc(repo)..add(const MovementsStarted()),
        child: const DashboardPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el panel muestra indicadores y las tres gráficas', (tester) async {
    await _pumpDashboard(tester);

    expect(find.text('Panel'), findsOneWidget);
    expect(find.text('Distribución por categoría'), findsOneWidget);
    expect(find.text('Ingresos'), findsWidgets);
    expect(find.text('Egresos'), findsWidgets);
    expect(
      find.text('7 movimientos en el período seleccionado'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Ingresos y egresos por mes'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ingresos y egresos por mes'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Saldo acumulado por día'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Saldo acumulado por día'), findsOneWidget);
  });

  testWidgets('los filtros de tipo actualizan el panel', (tester) async {
    await _pumpDashboard(tester);

    await tester.tap(find.byKey(const Key('dashboard_filter_expense')));
    await tester.pumpAndSettle();

    expect(
      find.text('4 movimientos en el período seleccionado'),
      findsOneWidget,
    );
  });

  testWidgets('estado vacío muestra mensaje en las gráficas', (tester) async {
    await _pumpDashboard(tester, repository: _EmptyWalletRepository());

    expect(
      find.text('0 movimientos en el período seleccionado'),
      findsOneWidget,
    );
    expect(find.text('No hay datos para estos filtros.'), findsWidgets);
  });

  testWidgets('estado de error muestra mensaje y botón reintentar', (
    tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: InMemoryWalletRepository(
        failFirstLoad: true,
        latency: Duration.zero,
      ),
    );

    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('exportar CSV copia el resumen y muestra confirmación', (
    tester,
  ) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await _pumpDashboard(tester);

    await tester.tap(find.byKey(const Key('dashboard_export_csv')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Resumen CSV copiado'), findsOneWidget);
    expect(copiedText, contains('categoria,movimientos,total_soles'));
  });
}
