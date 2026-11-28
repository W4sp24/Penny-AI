// "hide Transaction" because Firestore has its own class called Transaction,
// which would clash with our Transaction model.
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/errors/failure.dart';
import '../models/transaction.dart';
import 'transaction_repository.dart';

class FirestoreTransactionRepository implements TransactionRepository {
  FirestoreTransactionRepository({
    required this.baseCurrency,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final String baseCurrency;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  /// users/{uid}/transactions for the signed-in user.
  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure('Please sign in first.');
    return _firestore.collection('users').doc(uid).collection('transactions');
  }

  @override
  String newId() => _col.doc().id;

  
  @override
  Stream<List<Transaction>> watch(DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);

    final query = _col
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true);

    return query.snapshots().map((snapshot) {
      final list = <Transaction>[];
      for (final doc in snapshot.docs) {
        list.add(Transaction.fromMap(doc.data(), doc.id,
            baseCurrency: baseCurrency));
      }
      return list;
    });
  }



  @override
  Future<void> add(Transaction txn) async {
    final data = txn.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();
    _col.doc(txn.id).set(data).catchError(_ignoreError);
  }

  @override
  Future<void> update(Transaction txn) async {
    final data = txn.toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();
    _col.doc(txn.id).update(data).catchError(_ignoreError);
  }

  @override
  Future<void> delete(Transaction txn) async {
    _col.doc(txn.id).delete().catchError(_ignoreError);

    // Also remove the receipt photo, if there is one.
    final path = txn.receiptPath;
    if (path != null) {
      try {
        await _storage.ref(path).delete();
      } on FirebaseException {
        // The photo may already be gone; the transaction is deleted anyway.
      }
    }
  }

  // Does nothing with the error. See the note above the write methods.
  static void _ignoreError(Object error) {}
}
