import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/errors/failure.dart';
import '../default_categories.dart';
import '../models/app_user.dart';
import 'auth_repository.dart';


// may mga tutorial sa yt at nagpaturo ako kay gemini para dito -ethan.

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);


  @override
  Stream<AppUser?> get user {
    return _auth.authStateChanges().switchMap((fbUser) {
      if (fbUser == null) return Stream.value(null);

 
      return _userDoc(fbUser.uid)
          .snapshots()
          .where((snap) => snap.exists)
          .map((snap) => AppUser.fromMap(snap.data()!, fbUser.uid));
    });
  }

  @override
  Future<void> signUpWithEmail(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;

   
      final batch = _firestore.batch();
      final userDoc = _userDoc(uid);
      batch.set(userDoc, {
        ...AppUser(uid: uid, email: email, baseCurrency: 'PHP').toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      for (final category in defaultCategories) {
        batch.set(userDoc.collection('categories').doc(category.id), category.toMap());
      }
      await batch.commit();
    } on FirebaseAuthException catch (e) {
      throw Failure(_messageFor(e.code), code: e.code);
    } on FirebaseException catch (e) {
      throw Failure('Could not set up your account. Try again.', code: e.code);
    }
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw Failure(_messageFor(e.code), code: e.code);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static String _messageFor(String code) => switch (code) {
        'invalid-email' => 'That email address is not valid.',
        'email-already-in-use' => 'An account with that email already exists.',
        'weak-password' => 'Use a password with at least 6 characters.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Wrong email or password.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' => 'Too many tries. Please wait and try again.',
        'network-request-failed' => 'Needs an internet connection.',
        _ => 'Something went wrong. Please try again.',
      };
}
