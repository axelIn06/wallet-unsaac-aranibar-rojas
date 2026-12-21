import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/exchange/data/repositories/open_er_exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange/domain/entities/exchange_rate.dart';
import 'package:wallet_unsaac/features/exchange/domain/failures/exchange_rate_failure.dart';
import 'package:wallet_unsaac/features/exchange/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_event.dart';
import 'package:wallet_unsaac/features/exchange/presentation/blocs/exchange_rate/exchange_rate_state.dart';
import 'package:wallet_unsaac/features/exchange/presentation/widgets/exchange_rate_card.dart';

const _erJson = {
  'result': 'success',
  'base_code': 'USD',
  'time_last_update_utc': 'Mon, 21 Dec 2026 00:02:31 +0000',
  'rates': {'PEN': 3.74, 'EUR': 0.92},
};

class _FakeExchangeRateRepository implements ExchangeRateRepository {
  _FakeExchangeRateRepository({this.result, this.error});

  ExchangeRate? result;
  ExchangeRateException? error;
  int calls = 0;

  @override
  Future<ExchangeRate> fetchLatestRate() async {
    calls++;
    if (error != null) throw error!;
    return result!;
  }
}

void main() {
  group('OpenErExchangeRateRepository', () {
    test('decodifica USD a PEN y EUR correctamente', () async {
      final client = MockClient(
        (_) async => http.Response(jsonEncode(_erJson), 200),
      );
      final repo = OpenErExchangeRateRepository(
        client: client,
        endpoint: Uri.parse('https://example.test/v6/latest/USD'),
        retryDelay: Duration.zero,
      );

      final rate = await repo.fetchLatestRate();
      expect(rate.baseCode, 'USD');
      expect(rate.penRate, 3.74);
      expect(rate.eurRate, 0.92);
    });

    test('envía cabecera Bearer y traduce 401 sin reintentar', () async {
      var calls = 0;
      String? header;
      final client = MockClient((req) async {
        calls++;
        header = req.headers['Authorization'];
        return http.Response('unauthorized', 401);
      });
      final repo = OpenErExchangeRateRepository(
        client: client,
        endpoint: Uri.parse('https://example.test/v6/latest/USD'),
        apiKey: 'secret-er-key',
        retryDelay: Duration.zero,
      );

      await expectLater(
        repo.fetchLatestRate(),
        throwsA(
          isA<ExchangeRateException>().having(
            (e) => e.reason,
            'reason',
            ExchangeRateFailureReason.unauthorized,
          ),
        ),
      );
      expect(header, 'Bearer secret-er-key');
      expect(calls, 1);
    });

    test('reintenta 500 una vez y falla con error de servidor', () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('error', 500);
      });
      final repo = OpenErExchangeRateRepository(
        client: client,
        endpoint: Uri.parse('https://example.test/v6/latest/USD'),
        retryDelay: Duration.zero,
      );

      await expectLater(
        repo.fetchLatestRate(),
        throwsA(
          isA<ExchangeRateException>().having(
            (e) => e.reason,
            'reason',
            ExchangeRateFailureReason.server,
          ),
        ),
      );
      expect(calls, 2);
    });
  });

  group('ExchangeRateBloc y ExchangeRateCard', () {
    const sample = ExchangeRate(
      baseCode: 'USD',
      penRate: 3.74,
      eurRate: 0.92,
      updatedAtUtc: 'Mon, 21 Dec 2026 00:02:31 +0000',
    );

    blocTest<ExchangeRateBloc, ExchangeRateState>(
      'emite carga y tipo de cambio listo',
      build: () => ExchangeRateBloc(
        repository: _FakeExchangeRateRepository(result: sample),
      ),
      act: (bloc) => bloc.add(const ExchangeRateRequested()),
      expect: () => const [ExchangeRateLoading(), ExchangeRateReady(sample)],
    );

    testWidgets('tarjeta consulta, muestra error y reintenta', (tester) async {
      final repo = _FakeExchangeRateRepository(
        error: const ExchangeRateException(
          ExchangeRateFailureReason.network,
          ExchangeRateMessages.network,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ExchangeRateBloc>(
            create: (_) => ExchangeRateBloc(repository: repo),
            child: const Scaffold(body: ExchangeRateCard()),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('exchange_refresh')));
      await tester.pumpAndSettle();
      expect(find.text(ExchangeRateMessages.network), findsOneWidget);

      repo.error = null;
      repo.result = sample;
      await tester.tap(find.byKey(const Key('exchange_retry')));
      await tester.pumpAndSettle();
      expect(find.text('1 USD = 3.74 PEN'), findsOneWidget);
      expect(repo.calls, 2);
    });
  });
}
