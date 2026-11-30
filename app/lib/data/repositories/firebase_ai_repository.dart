import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show Uint8List, debugPrint;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:intl/intl.dart';

import '../../core/config/emulator_config.dart';
import '../../core/errors/failure.dart';
import '../models/category.dart';
import '../models/scan_result.dart';
import 'ai_repository.dart';

//Nagpatulong ako sa AI sa pag implement AI Features hehe


class FirebaseAiRepository implements AiRepository {
  FirebaseAiRepository({
    FirebaseFunctions? functions,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _functions = functions ??
            FirebaseFunctions.instanceFor(region: EmulatorConfig.functionsRegion),
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFunctions _functions;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  @override
  Future<String> uploadReceipt(File photo, String txnId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure('Please sign in first.');

    final bytes = await FlutterImageCompress.compressWithFile(
      photo.path,
      minWidth: 1600,
      minHeight: 1600,
      quality: 80,
      format: CompressFormat.jpeg,
    );
    if (bytes == null) throw const Failure('Could not read that photo.');

    final path = 'receipts/$uid/$txnId.jpg';
    try {
      await _storage
          .ref(path)
          .putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    } on FirebaseException catch (e) {
      throw Failure('Upload failed. Check your connection.', code: e.code);
    }
    return path;
  }

  @override
  Future<Uint8List> loadReceipt(String storagePath) async {
    const failed = Failure('Could not load the photo. Check your connection.');
    try {
      // Uploads are capped at 5 MB (storage.rules).
      final bytes = await _storage
          .ref(storagePath)
          .getData(5 * 1024 * 1024)
          .timeout(const Duration(seconds: 20));
      if (bytes == null) throw failed;
      return bytes;
    } on FirebaseException catch (e) {
      throw Failure(failed.message, code: e.code);
    } on TimeoutException {
      throw failed;
    }
  }

  @override
  Future<ScanResult> scanReceipt(
    String storagePath, {
    required String baseCurrency,
    required List<Category> categories,
  }) {
    return _call('scan_receipt', {
      'storagePath': storagePath,
      'baseCurrency': baseCurrency,
      'categories': _categoryRefs(categories),
    });
  }

  @override
  Future<ScanResult> parseText(
    String text, {
    required String baseCurrency,
    required List<Category> categories,
  }) {
    return _call('parse_quick_add', {
      'text': text,
      'baseCurrency': baseCurrency,
      'today': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      'categories': _categoryRefs(categories),
    });
  }

  Future<ScanResult> _call(String name, Map<String, dynamic> data) async {
    try {
      final response = await _functions.httpsCallable(name).call(data);
      return ScanResult.fromMap(Map<String, dynamic>.from(response.data as Map));
    } on FirebaseFunctionsException catch (e) {
      debugPrint('[AI] $name failed: code=${e.code} message=${e.message} details=${e.details}');
      throw Failure(_messageFor(e.code), code: e.code);
    }
  }

  // The backend only needs id + name for each category.
  List<Map<String, String>> _categoryRefs(List<Category> categories) {
    final refs = <Map<String, String>>[];
    for (final c in categories) {
      refs.add({'id': c.id, 'name': c.name});
    }
    return refs;
  }

  /// Turns a Cloud Functions error code into a message the user can read.
  static String _messageFor(String code) {
    if (code == 'resource-exhausted') {
      return 'Daily AI limit reached. Enter it manually.';
    }
    if (code == 'invalid-argument') return "That doesn't look like a receipt.";
    if (code == 'unavailable') return 'Needs an internet connection.';
    if (code == 'unauthenticated') return 'Please sign in again.';
    return 'Something went wrong. Enter it manually.';
  }
}
