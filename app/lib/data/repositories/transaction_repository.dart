import '../models/transaction.dart';

abstract class TransactionRepository {
  Stream<List<Transaction>> watchTransactions(); // FR-22
  Future<void> add(Transaction txn); // FR-06
  Future<void> update(Transaction txn); // FR-07
  Future<void> delete(String txnId); // FR-07
}
