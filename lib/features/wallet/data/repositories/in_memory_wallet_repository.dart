import 'dart:async';
import '../../domain/entities/movement.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/repositories/wallet_repository.dart';

class InMemoryWalletRepository implements WalletRepository {
  InMemoryWalletRepository({
    this.latency = const Duration(milliseconds: 650),
    Iterable<Movement>? seed,
    bool failFirstLoad = false,
    bool failFirstAdd = false,
  }) : _failNextAdd = failFirstAdd,
       _items = List.of(seed ?? _demo),
       _failNextLoad = failFirstLoad;

  final List<Movement> _items;
  final _changes = StreamController<void>.broadcast(sync: true);
  WalletSummary get _active =>
      WalletSummary(_items.where((m) => m.deletedAt == null));
  Stream<T> _watch<T>(T Function() read) => Stream.multi((sink) {
    final sub = _changes.stream.listen((_) => sink.addSync(read()));
    sink.addSync(read());
    sink.onCancel = sub.cancel;
  });
  @override
  Stream<WalletSummary> watchSummary() => _watch(() => _active);
  @override
  Stream<WalletSummary> watchMonth(DateTime month) => _watch(() {
    final rows =
        _active.movements
            .where(
              (m) => m.date.year == month.year && m.date.month == month.month,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return WalletSummary(rows);
  });
  @override
  Stream<List<Movement>> watchTrash() =>
      _watch(() => List.unmodifiable(_items.where((m) => m.deletedAt != null)));
  @override
  Future<WalletSummary> softDelete(String id) => removeMovement(id);
  @override
  Future<WalletSummary> restore(String id) async {
    final index = _items.indexWhere((m) => m.id == id);
    if (index >= 0) _items[index] = _items[index].copyWith(restore: true);
    _changes.add(null);
    return _active;
  }

  final Duration latency;
  bool _failNextLoad;
  bool _failNextAdd;

  @override
  Future<WalletSummary> fetchSummary() async {
    await Future<void>.delayed(latency);
    if (_failNextLoad) {
      _failNextLoad = false;
      throw Exception('Fallo simulado para la evidencia del reto 3.');
    }
    return _active;
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    await Future<void>.delayed(latency);
    if (_failNextAdd) {
      _failNextAdd = false;
      throw StateError('Fallo de alta simulado');
    }
    if (_items.any((item) => item.id == movement.id)) {
      throw StateError('Identificador repetido');
    }
    _items.insert(0, movement);
    _changes.add(null);
    return _active;
  }

  @override
  Future<WalletSummary> removeMovement(String id) async {
    await Future<void>.delayed(latency);
    final i = _items.indexWhere((m) => m.id == id);
    if (i >= 0) _items[i] = _items[i].copyWith(deletedAt: DateTime.now());
    _changes.add(null);
    return _active;
  }

  @override
  Future<WalletSummary> clearMovements() async {
    await Future<void>.delayed(latency);
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].deletedAt == null) {
        _items[i] = _items[i].copyWith(deletedAt: DateTime.now());
      }
    }
    _changes.add(null);
    return _active;
  }

  @override
  Future<WalletSummary> updateMovement(Movement movement) async {
    await Future<void>.delayed(latency);
    final index = _items.indexWhere((item) => item.id == movement.id);
    if (index < 0) throw StateError('Movimiento inexistente');
    _items[index] = movement;
    _changes.add(null);
    return _active;
  }

  static final _demo = [
    Movement(
      "tx-001",
      'Plan de internet',
      'Servicios',
      DateTime(2026, 11, 7),
      8990,
      MovementType.expense,
    ),
    Movement(
      "demo-2",
      'Almuerzo en el comedor',
      'Alimentación',
      DateTime(2026, 11, 6),
      750,
      MovementType.expense,
    ),
    Movement(
      "demo-3",
      'Pasajes al campus',
      'Transporte',
      DateTime(2026, 11, 6),
      4800,
      MovementType.expense,
    ),
    Movement(
      "demo-4",
      'Venta de apuntes',
      'Ingreso extra',
      DateTime(2026, 11, 5),
      12000,
      MovementType.income,
    ),
    Movement(
      "demo-5",
      'Pensión universitaria',
      'Educación',
      DateTime(2026, 11, 4),
      35000,
      MovementType.expense,
    ),
    Movement(
      "demo-6",
      'Beca de comedor',
      'Beca',
      DateTime(2026, 11, 3),
      45000,
      MovementType.income,
    ),
    Movement(
      "demo-7",
      'Sueldo de prácticas',
      'Trabajo',
      DateTime(2026, 11, 2),
      120000,
      MovementType.income,
    ),
  ];
}
