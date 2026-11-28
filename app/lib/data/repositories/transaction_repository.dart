import '../models/transaction.dart';


abstract class TransactionRepository {

  String newId();


  Stream<List<Transaction>> watch(DateTime month);

  Future<void> add(Transaction txn); 
  Future<void> update(Transaction txn); 

  Future<void> delete(Transaction txn); 
}
