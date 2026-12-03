import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/movement.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/repositories/wallet_repository.dart';

class MovementMapper {
  static DateTime? _date(Object? v) => v is Timestamp ? v.toDate() : null;
  static Movement read(String id, Map<String, dynamic> d) {
    final amount = d['amount'];
    return Movement(
      id,
      d['title'] is String ? d['title'] : 'Sin título',
      d['category'] is String ? d['category'] : '',
      _date(d['date']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      amount is num && amount.isFinite ? (amount * 100).round() : 0,
      d['type'] == 'income' ? MovementType.income : MovementType.expense,
      deletedAt: _date(d['deletedAt']),
      createdAt: _date(d['createdAt']),
      updatedAt: _date(d['updatedAt']),
      createdBy: d['createdBy'] is String ? d['createdBy'] : null,
    );
  }

  static Map<String, dynamic> fields(Movement m) => {
    'title': m.description,
    'category': m.category,
    'amount': m.cents / 100,
    'type': m.type.name,
    'date': Timestamp.fromDate(m.date),
  };
}

class FirestoreWalletRepository implements WalletRepository {
  FirestoreWalletRepository(FirebaseFirestore db, this.uid)
    : rows = db.collection('users').doc(uid).collection('transactions');
  final String uid;
  final CollectionReference<Map<String, dynamic>> rows;
  Query<Map<String, dynamic>> get active =>
      rows.where('deletedAt', isNull: true).orderBy('date', descending: true);
  WalletSummary _read(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      WalletSummary(
        snapshot.docs.map((d) => MovementMapper.read(d.id, d.data())),
      );
  @override
  Stream<WalletSummary> watchSummary() => active.snapshots().map(_read);
  @override
  Stream<WalletSummary> watchMonth(DateTime month) => active
      .where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(
          DateTime(month.year, month.month),
        ),
      )
      .where(
        'date',
        isLessThan: Timestamp.fromDate(DateTime(month.year, month.month + 1)),
      )
      .snapshots()
      .map(_read);
  @override
  Stream<List<Movement>> watchTrash() => rows
      .where('deletedAt', isNull: false)
      .orderBy('deletedAt', descending: true)
      .snapshots()
      .map((s) => _read(s).movements);
  @override
  Future<WalletSummary> fetchSummary() async => _read(await active.get());
  @override
  Future<WalletSummary> addMovement(Movement m) async {
    await rows.doc(m.id).set({
      ...MovementMapper.fields(m),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'deletedAt': null,
    });
    return fetchSummary();
  }

  Future<WalletSummary> _update(String id, Map<String, dynamic> fields) async {
    await rows.doc(id).update({
      ...fields,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return fetchSummary();
  }

  @override
  Future<WalletSummary> updateMovement(Movement m) =>
      _update(m.id, MovementMapper.fields(m));
  @override
  Future<WalletSummary> removeMovement(String id) => softDelete(id);
  @override
  Future<WalletSummary> softDelete(String id) =>
      _update(id, {'deletedAt': FieldValue.serverTimestamp()});
  @override
  Future<WalletSummary> restore(String id) => _update(id, {'deletedAt': null});
  @override
  Future<WalletSummary> clearMovements() async {
    final docs = (await active.get()).docs;
    for (var offset = 0; offset < docs.length; offset += 400) {
      final batch = rows.firestore.batch();
      for (final doc in docs.skip(offset).take(400)) {
        batch.update(doc.reference, {
          'deletedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
    return fetchSummary();
  }
}
