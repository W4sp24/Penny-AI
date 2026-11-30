import 'package:flutter/material.dart';

import '../../../data/models/scan_result.dart';
import '../../../data/models/transaction.dart';

/// Holds what is typed and picked in [TransactionFields].
///
/// It is plain UI state (like a TextEditingController). Saving is the
/// TransactionBloc's job: the screen reads these values and sends them in
/// a TransactionSaveRequested event.
class TransactionFormController extends ChangeNotifier {
  TransactionFormController({Transaction? existing}) {
    if (existing != null) {
      type = existing.type;
      amount.text = amountTextFor(existing.amount.minor);
      categoryId = existing.categoryId;
      merchant.text = existing.merchant;
      note.text = existing.note;
      date = existing.date;
      source = existing.source;
    }
    // Rebuild the form (e.g. the Save button) whenever a field changes.
    amount.addListener(notifyListeners);
    merchant.addListener(notifyListeners);
  }

  final amount = TextEditingController();
  final merchant = TextEditingController();
  final note = TextEditingController();
  TransactionType type = TransactionType.expense;
  String? categoryId;
  DateTime date = DateTime.now();

  /// How the transaction was made: typed, scanned, or from a quick-add
  /// sentence. Saved on the transaction (FR-17).
  TransactionSource source = TransactionSource.manual;

  /// How many times Penny has filled the form; [TransactionFields] replays
  /// its entrance when this goes up.
  int fills = 0;

  /// The category Penny picked last, for the "Penny suggests" note.
  String? suggestedCategoryId;

  /// The amount in centavos, or null if the text is empty or not a number.
  int? get amountMinor {
    final value = double.tryParse(amount.text.replaceAll(',', ''));
    if (value == null) return null;
    return (value * 100).round();
  }

  bool get hasAmount => (amountMinor ?? 0) > 0;

  /// True when the form can be saved: an amount above zero and a category.
  bool get isComplete => hasAmount && categoryId != null;

  void setType(TransactionType value) {
    if (value == type) return;
    type = value;
    categoryId = null; // categories differ between expense and income
    notifyListeners();
  }

  void setCategory(String id) {
    categoryId = id;
    notifyListeners();
  }

  void setDate(DateTime value) {
    date = value;
    notifyListeners();
  }

  /// Fills the form with what Penny read (a scan or a quick-add sentence).
  /// Fields Penny didn't find are left as they are.
  void applyResult(ScanResult result) {
    if (result.type != null) type = result.type!;
    if (result.total != null) amount.text = amountTextFor(result.total!.minor);
    if (result.merchant != null) merchant.text = result.merchant!;
    if (result.date != null) date = result.date!;
    if (result.categoryId != null) {
      categoryId = suggestedCategoryId = result.categoryId;
    }
    fills++;
    notifyListeners();
  }

  /// Applies a "Tell Penny to change something" sentence on top of a scan.
  /// Penny answers "today" when no date was mentioned, so that date is
  /// ignored and the receipt's own date stays. The source stays too.
  void applyCorrection(ScanResult result) {
    final keptDate = date;
    final keptType = type;
    applyResult(result);
    final answered = result.date;
    if (answered != null && DateUtils.isSameDay(answered, DateTime.now())) {
      date = keptDate;
    }
    // Categories differ between expense and income.
    if (type != keptType && result.categoryId == null) categoryId = null;
    notifyListeners();
  }

  /// Same as [applyResult], and marks the transaction as quick-add.
  void applyQuickAdd(ScanResult result) {
    source = TransactionSource.quickAdd;
    applyResult(result);
  }

  /// 18050 -> "180.50", 18000 -> "180".
  static String amountTextFor(int minor) {
    if (minor % 100 == 0) return (minor ~/ 100).toString();
    return (minor / 100).toStringAsFixed(2);
  }

  @override
  void dispose() {
    amount.dispose();
    merchant.dispose();
    note.dispose();
    super.dispose();
  }
}
