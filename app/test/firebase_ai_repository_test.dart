import 'package:app/core/errors/failure.dart';
import 'package:app/data/default_categories.dart';
import 'package:app/data/repositories/firebase_ai_repository.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFunctions extends Mock implements FirebaseFunctions {}

class MockCallable extends Mock implements HttpsCallable {}

class MockResult extends Mock implements HttpsCallableResult<dynamic> {}

class MockStorage extends Mock implements FirebaseStorage {}

class MockAuth extends Mock implements FirebaseAuth {}

void main() {
  late MockFunctions functions;
  late MockCallable callable;
  late FirebaseAiRepository repo;

  setUp(() {
    functions = MockFunctions();
    callable = MockCallable();
    repo = FirebaseAiRepository(
      functions: functions,
      storage: MockStorage(),
      auth: MockAuth(),
    );
    when(() => functions.httpsCallable(any())).thenReturn(callable);
  });

  test('parseText sends the categories and returns a ScanResult', () async {
    final result = MockResult();
    when(() => result.data).thenReturn({
      'type': 'expense',
      'amountMinor': 18000,
      'currency': 'PHP',
      'merchant': 'Jollibee',
      'suggestedCategoryId': 'food',
      'confidence': 0.9,
    });
    when(() => callable.call(any())).thenAnswer((_) async => result);

    final scan = await repo.parseText(
      'lunch 180 at Jollibee',
      baseCurrency: 'PHP',
      categories: defaultCategories,
    );

    expect(scan.total!.minor, 18000);
    expect(scan.categoryId, 'food');
    expect(scan.isLowConfidence, false);

    final sent = verify(() => callable.call(captureAny())).captured.single
        as Map<String, dynamic>;
    expect(sent['text'], 'lunch 180 at Jollibee');
    expect((sent['categories'] as List).first, {'id': 'food', 'name': 'Food'});
    verify(() => functions.httpsCallable('parse_quick_add')).called(1);
  });

  test('a backend error code becomes a friendly Failure', () async {
    when(() => callable.call(any())).thenThrow(
      // ignore: invalid_use_of_protected_member
      FirebaseFunctionsException(message: 'limit', code: 'resource-exhausted'),
    );

    expect(
      () => repo.scanReceipt(
        'receipts/u1/t1.jpg',
        baseCurrency: 'PHP',
        categories: defaultCategories,
      ),
      throwsA(
        isA<Failure>()
            .having((f) => f.code, 'code', 'resource-exhausted')
            .having((f) => f.message, 'message', contains('limit')),
      ),
    );
  });

  test('an unknown error code falls back to a generic message', () async {
    when(() => callable.call(any())).thenThrow(
      // ignore: invalid_use_of_protected_member
      FirebaseFunctionsException(message: 'boom', code: 'internal'),
    );

    expect(
      () => repo.parseText('x', baseCurrency: 'PHP', categories: const []),
      throwsA(isA<Failure>().having((f) => f.message, 'message', contains('manually'))),
    );
  });
}
