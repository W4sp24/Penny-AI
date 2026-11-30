// ===========================================================================
// TEMPORARY-DEMO-MODE: REMOVE BEFORE THE REAL BUILD
// ===========================================================================
// While [kDemoMode] is true, the app does NOT use Firebase at all:
// - you start already signed in as "Demo user" (no email or password),
// - transactions live in memory with some sample data (lost on restart),
// - "Tell Penny" and receipt scanning give made-up answers after a short
//   wait, so the screens can be clicked through without the backend.
// Logging out shows the Login screen; any email and an 8+ character
// password signs you back in.
//
// To turn it off: set kDemoMode to false (app.dart then uses the Firebase
// repositories again). To remove it completely: delete this file and the
// kDemoMode lines in app.dart. Search the code for "TEMPORARY-DEMO-MODE".
// ===========================================================================

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../data/default_categories.dart';
import '../../data/models/app_user.dart';
import '../../data/models/category.dart';
import '../../data/models/scan_result.dart';
import '../../data/models/transaction.dart';
import '../../data/repositories/ai_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../errors/failure.dart';
import '../money/money.dart';

/// TEMPORARY-DEMO-MODE: true = fake data, no sign-in, no internet.
const kDemoMode = false;

const _demoUser = AppUser(
  uid: 'demo-user',
  email: 'demo@penny.app',
  displayName: 'Demo user',
  baseCurrency: 'PHP',
);

/// Starts signed in. Sign in / sign up accept anything.
class DemoAuthRepository implements AuthRepository {
  AppUser? _current = _demoUser;
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> get user async* {
    yield _current;
    yield* _changes.stream;
  }

  void _set(AppUser? user) {
    _current = user;
    _changes.add(user);
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _set(AppUser(uid: 'demo-user', email: email, baseCurrency: 'PHP'));
  }

  @override
  Future<void> signUpWithEmail(String email, String password, String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _set(AppUser(
        uid: 'demo-user', email: email, displayName: name, baseCurrency: 'PHP'));
  }

  @override
  Future<void> signOut() async => _set(null);
}

/// Keeps transactions in a list in memory, starting with a few samples.
class DemoTransactionRepository implements TransactionRepository {
  DemoTransactionRepository() {
    final now = DateTime.now();
    DateTime day(int daysAgo) =>
        DateTime(now.year, now.month, now.day, 12).subtract(Duration(days: daysAgo));
    _items.addAll([
      _sample('food', 486, 'Sampaguita Mart', day(0), receipt: true),
      _sample('transport', 200, 'Train card reload', day(0)),
      _sample('food', 165, 'Kape Uno Café', day(1), receipt: true),
      _sample('bills', 1250, 'Electric bill', day(2), receipt: true),
      _sample('allowance', 5000, 'Allowance', day(3), income: true),
      _sample('load_internet', 100, 'Phone load', day(4)),
    ]);
  }

  final _items = <Transaction>[];
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  Transaction _sample(String categoryId, int pesos, String merchant,
      DateTime date, {bool receipt = false, bool income = false}) {
    final id = newId();
    return Transaction(
      id: id,
      type: income ? TransactionType.income : TransactionType.expense,
      amount: Money(pesos * 100, 'PHP'),
      baseAmount: Money(pesos * 100, 'PHP'),
      fxDate: '${date.year}-${date.month}-${date.day}',
      categoryId: categoryId,
      merchant: merchant,
      date: date,
      receiptPath: receipt ? 'demo/$id.jpg' : null,
    );
  }

  List<Transaction> _monthOf(DateTime month) => _items
      .where((t) => t.date.year == month.year && t.date.month == month.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  @override
  String newId() => 'demo-${_nextId++}';

  @override
  Stream<List<Transaction>> watch(DateTime month) async* {
    yield _monthOf(month);
    await for (final _ in _changes.stream) {
      yield _monthOf(month);
    }
  }

  @override
  Future<void> add(Transaction txn) async {
    _items.add(txn);
    _changes.add(null);
  }

  @override
  Future<void> update(Transaction txn) async {
    _items.removeWhere((t) => t.id == txn.id);
    _items.add(txn);
    _changes.add(null);
  }

  @override
  Future<void> delete(Transaction txn) async {
    _items.removeWhere((t) => t.id == txn.id);
    _changes.add(null);
  }
}

/// The 11 default categories.
class DemoCategoryRepository implements CategoryRepository {
  @override
  Stream<List<Category>> watch() => Stream.value(defaultCategories);
}

/// Made-up answers instead of the Python backend.
class DemoAiRepository implements AiRepository {
  @override
  Future<String> uploadReceipt(File photo, String txnId) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return 'demo/$txnId.jpg';
  }

  /// Demo receipts have no real photo.
  @override
  Future<Uint8List> loadReceipt(String storagePath) async =>
      throw const Failure('No photo in demo mode.');

  /// Always "reads" the same receipt.
  @override
  Future<ScanResult> scanReceipt(String storagePath,
      {required String baseCurrency,
      required List<Category> categories}) async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    return ScanResult(
      merchant: 'Sampaguita Mart',
      total: Money(48600, baseCurrency),
      date: DateTime.now(),
      categoryId: 'food',
      type: TransactionType.expense,
      confidence: 0.92,
    );
  }

  /// A very small guess: the first number is the amount, the words after
  /// "at" are the store, and a few keywords pick the category.
  @override
  Future<ScanResult> parseText(String text,
      {required String baseCurrency,
      required List<Category> categories}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final lower = text.toLowerCase();
    final number = RegExp(r'\d+(\.\d{1,2})?').firstMatch(lower)?.group(0);
    final at = RegExp(r'\bat (.+)$').firstMatch(text)?.group(1)?.trim();
    const keywords = {
      'lunch': 'food', 'dinner': 'food', 'breakfast': 'food', 'coffee': 'food',
      'jeep': 'transport', 'grab': 'transport', 'fare': 'transport',
      'load': 'load_internet', 'bill': 'bills', 'salary': 'salary',
      'allowance': 'allowance',
    };
    String? categoryId;
    for (final entry in keywords.entries) {
      if (lower.contains(entry.key)) categoryId = entry.value;
    }
    final income = categoryId == 'salary' || categoryId == 'allowance';
    return ScanResult(
      merchant: at,
      total: number == null ? null : Money.fromDecimal(number, baseCurrency),
      date: DateTime.now(),
      categoryId: categoryId,
      type: income ? TransactionType.income : TransactionType.expense,
      confidence: number == null ? 0.3 : 0.9,
    );
  }
}
