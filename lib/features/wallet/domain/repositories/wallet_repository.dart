import '../entities/movement.dart';
import '../entities/wallet_summary.dart';

abstract interface class WalletRepository {
  Stream<WalletSummary> watchSummary();
  Stream<WalletSummary> watchMonth(DateTime month);
  Stream<List<Movement>> watchTrash();
  Future<WalletSummary> softDelete(String id);
  Future<WalletSummary> restore(String id);
  Future<WalletSummary> fetchSummary();
  Future<WalletSummary> addMovement(Movement movement);
  Future<WalletSummary> removeMovement(String id);
  Future<WalletSummary> updateMovement(Movement movement);
  Future<WalletSummary> clearMovements();
}
