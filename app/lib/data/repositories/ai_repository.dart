import 'dart:io';

import '../models/category.dart';
import '../models/scan_result.dart';

/// Talks to the Python backend (scan_receipt, parse_quick_add) and uploads
/// receipt photos. It only returns suggestions; saving a transaction is
/// TransactionRepository's job. All methods throw a Failure on error.
abstract class AiRepository {
  /// Resizes the photo (NFR-04) and uploads it to receipts/{uid}/{txnId}.jpg.
  /// Returns the Storage path.
  Future<String> uploadReceipt(File photo, String txnId); // FR-10, FR-13


  Future<ScanResult> scanReceipt(
    String storagePath, {
    required String baseCurrency,
    required List<Category> categories,
  });


  Future<ScanResult> parseText(
    String text, {
    required String baseCurrency,
    required List<Category> categories,
  });
}
