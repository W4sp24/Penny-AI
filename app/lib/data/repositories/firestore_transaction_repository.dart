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

    return _col
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => [
              for (final doc in snap.docs)
                Transaction.fromMap(doc.data(), doc.id, baseCurrency: baseCurrency),
            ]);
  }

  @override
  Future<void> add(Transaction txn) async {
 
    _col.doc(txn.id).set({
      ...txn.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_ignoreBackground);
  }

  @override
  Future<void> update(Transaction txn) async {
    _col.doc(txn.id).update({
      ...txn.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_ignoreBackground);
  }

  @override
  Future<void> delete(Transaction txn) async {
    _col.doc(txn.id).delete().catchError(_ignoreBackground);

    final path = txn.receiptPath;
    if (path != null) {

      try {
        await _storage.ref(path).delete();
      } on FirebaseException {
        // ignore
      }
    }
  }


  static void _ignoreBackground(Object error) {}
}
