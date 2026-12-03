import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

void main() {
  Movement row(String id, DateTime date) =>
      Movement(id, 'Libro', 'Estudios', date, 1234, MovementType.expense);
  test('Mapper conserva ID, importe, fechas y autor', () {
    final date = DateTime(2026, 11, 23);
    final fields = MovementMapper.fields(row('a', date));
    expect(fields['date'], isA<Timestamp>());
    expect(fields['amount'], 12.34);
    final mapped = MovementMapper.read('a', {
      ...fields,
      'createdBy': 'autora',
      'createdAt': fields['date'],
      'updatedAt': fields['date'],
    });
    expect(mapped.id, 'a');
    expect(mapped.createdAt, date);
    expect(mapped.updatedAt, date);
    expect(mapped.createdBy, 'autora');
    expect(mapped.cents, 1234);
  });
  test('Valores seguros en lectura incompleta', () {
    final m = MovementMapper.read('b', {});
    expect(m.cents, 0);
    expect(m.description, 'Sin título');
  });
  test('Mes incluye inicio, excluye siguiente y ordena', () async {
    final repo = InMemoryWalletRepository(
      seed: [
        row('otro', DateTime(2027)),
        row('primero', DateTime(2026, 12)),
        row('ultimo', DateTime(2026, 12, 31)),
      ],
    );
    expect(
      (await repo.watchMonth(DateTime(2026, 12)).first).movements.map(
        (m) => m.id,
      ),
      ['ultimo', 'primero'],
    );
  });
  test(
    'El stream emite estado inicial y cambio; papelera conserva ID',
    () async {
      final m = row('a', DateTime(2026));
      final repo = InMemoryWalletRepository(seed: [m], latency: Duration.zero);
      final result = repo
          .watchSummary()
          .take(2)
          .map((s) => s.movements.length)
          .toList();
      await repo.softDelete(m.id);
      expect(await result, [1, 0]);
      final tomb = (await repo.watchTrash().first).single;
      expect(tomb.id, m.id);
      expect(tomb.deletedAt, isNotNull);
    },
  );
}
