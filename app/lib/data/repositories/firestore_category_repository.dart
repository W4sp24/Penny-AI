import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/failure.dart';
import '../models/category.dart';
import 'category_repository.dart';

class FirestoreCategoryRepository implements CategoryRepository {
  FirestoreCategoryRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure('Please sign in first.');
    return _firestore.collection('users').doc(uid).collection('categories');
  }

  @override
  Stream<List<Category>> watch() {
    return _col.orderBy('name').snapshots().map((snap) => [
          for (final doc in snap.docs) Category.fromMap(doc.data(), doc.id),
        ]);
  }
}
