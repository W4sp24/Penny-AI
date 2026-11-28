abstract class AiRepository {
  /// Calls the `scan_receipt` function (FR-11).
  Future<Map<String, dynamic>> scanReceipt({
    required String storagePath,
    required String baseCurrency,
    required List<Map<String, String>> categories,
  });

  /// Calls the `parse_quick_add` function (FR-16).
  Future<Map<String, dynamic>> parseQuickAdd({
    required String text,
    required String baseCurrency,
    required List<Map<String, String>> categories,
  });
}
