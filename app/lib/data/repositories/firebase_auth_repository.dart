import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    final controller = StreamController<AppUser?>();
    StreamSubscription? profileListener;

    final authListener = _auth.authStateChanges().listen((firebaseUser) {

      profileListener?.cancel();

      if (firebaseUser == null) {
        controller.add(null);
        return;
      }

      profileListener = _userDoc(firebaseUser.uid).snapshots().listen((snap) {
        if (snap.exists) {
          controller.add(AppUser.fromMap(snap.data()!, firebaseUser.uid));
        }
      });
    });


    controller.onCancel = () {
      profileListener?.cancel();
      authListener.cancel();
    };

    return controller.stream;
  }

  @override
  Future<void> signUpWithEmail(
      String email, String password, String name) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
  
      final batch = _firestore.batch();
      final userDoc = _userDoc(uid);

      final profile = AppUser(
              uid: uid, email: email, displayName: name, baseCurrency: 'PHP')
          .toMap();
      profile['createdAt'] = FieldValue.serverTimestamp();
      batch.set(userDoc, profile);


      for (final category in defaultCategories) {
        final categoryDoc = userDoc.collection('categories').doc(category.id);
        batch.set(categoryDoc, category.toMap());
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

  /// Turns a Firebase error code into a message the user can read.
  static String _messageFor(String code) {
    if (code == 'invalid-email') return 'That email address is not valid.';
    if (code == 'email-already-in-use') {
      return 'An account with that email already exists.';
    }
    if (code == 'weak-password') {
      return 'Use a password with at least 6 characters.';
    }
    if (code == 'user-not-found' ||
        code == 'wrong-password' ||
        code == 'invalid-credential') {
      return 'Wrong email or password.';
    }
    if (code == 'user-disabled') return 'This account has been disabled.';
    if (code == 'too-many-requests') {
      return 'Too many tries. Please wait and try again.';
    }
    if (code == 'network-request-failed') return 'Needs an internet connection.';
    return 'Something went wrong. Please try again.';
  }
}
