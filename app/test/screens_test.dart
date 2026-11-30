import 'package:app/core/dev/demo_mode.dart';
import 'package:app/core/errors/failure.dart';
import 'package:app/core/money/money.dart';
import 'package:app/core/routing/app_router.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/data/models/transaction.dart';
import 'package:app/data/repositories/ai_repository.dart';
import 'package:app/data/repositories/auth_repository.dart';
import 'package:app/data/repositories/category_repository.dart';
import 'package:app/data/repositories/transaction_repository.dart';
import 'package:app/features/auth/cubit/auth_cubit.dart';
import 'package:app/features/auth/screens/auth_screen.dart';
import 'package:app/features/history/widgets/receipt_sheet.dart';
import 'package:app/features/shared-screen-components/shared_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAiRepository extends Mock implements AiRepository {}

/// The whole app on the in-memory demo repositories.
Widget demoApp() => MultiRepositoryProvider(
  providers: [
    RepositoryProvider<AuthRepository>(create: (_) => DemoAuthRepository()),
    RepositoryProvider<TransactionRepository>(
      create: (_) => DemoTransactionRepository(),
    ),
    RepositoryProvider<CategoryRepository>(
      create: (_) => DemoCategoryRepository(),
    ),
    RepositoryProvider<AiRepository>(create: (_) => DemoAiRepository()),
  ],
  child: BlocProvider(
    create: (context) => AuthCubit(context.read<AuthRepository>()),
    child: MaterialApp.router(
      theme: AppTheme.light,
      routerConfig: appRouter,
      // Same bounce as app.dart.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        physics: const BouncingScrollPhysics(),
      ),
    ),
  ),
);

/// A small phone: anything that overflows makes the test fail.
void smallPhone(WidgetTester tester, double textScale) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final scale in [1.0, 1.3]) {
    testWidgets('sign up, log in and errors fit at ${scale}x', (tester) async {
      smallPhone(tester, scale);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider(
            create: (_) => AuthCubit(DemoAuthRepository()),
            child: const AuthScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final button = find.widgetWithText(PennyButton, 'Create account');
      await tester.ensureVisible(button);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(button);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter your email.'), findsOneWidget);
      await tester.ensureVisible(find.text('Log in'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Log in'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Name'), findsNothing);
    });

    testWidgets('budget, history and the add sheet work at ${scale}x', (
      tester,
    ) async {
      smallPhone(tester, scale);
      await tester.pumpWidget(demoApp());
      await tester.pumpAndSettle();
      expect(find.text('Try “lunch 180 at Jollibee”'), findsOneWidget);

      // History: a row with a receipt opens the half sheet.
      await tester.tap(
        find.descendant(
          of: find.byType(PennyTabBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sampaguita Mart').last);
      await tester.tap(find.text('Sampaguita Mart').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit transaction'), findsOneWidget);
      expect(find.textContaining("couldn't load the photo"), findsOneWidget);
      await tester.binding.handlePopRoute(); // Android back
      await tester.pumpAndSettle();

      // Add: Penny fills the form, then it can be saved.
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(find.text('New transaction'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'e.g. lunch 180 at Jollibee'),
        'lunch 180 at Jollibee',
      );
      await tester.tap(find.byTooltip('Ask Penny'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Add ₱180.00 to Food'), findsOneWidget);
      await tester.tap(find.text('Add ₱180.00 to Food'));
      await tester.pumpAndSettle();
      expect(find.text('New transaction'), findsNothing);
      expect(find.text('Transaction added'), findsOneWidget);
    });
  }

  testWidgets('the add sheet opens on Tell Penny, keeps Save above the '
      'keyboard and closes when dragged down', (tester) async {
    smallPhone(tester, 1);
    await tester.pumpWidget(demoApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tell Penny'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tell Penny'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(PennyButton, 'Add transaction');
    expect(tester.getBottomLeft(save).dy, lessThanOrEqualTo(360));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tester.fling(
      find.text('Penny fills in the details below. You check them, then save.'),
      const Offset(0, 300),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.text('New transaction'), findsNothing);
  });

  testWidgets('the receipt sheet reports a photo that will not load', (
    tester,
  ) async {
    final ai = MockAiRepository();
    when(
      () => ai.loadReceipt('receipts/u/1.jpg'),
    ).thenAnswer((_) async => throw const Failure('offline'));
    await tester.pumpWidget(
      RepositoryProvider<AiRepository>.value(
        value: ai,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: ReceiptSheet(
              title: 'Jollibee',
              categoryName: 'Food',
              txn: Transaction(
                id: '1',
                type: TransactionType.expense,
                amount: const Money(48600, 'PHP'),
                baseAmount: const Money(48600, 'PHP'),
                fxDate: '2026-11-29',
                categoryId: 'food',
                date: DateTime(2026, 11, 29),
                source: TransactionSource.scan,
                receiptPath: 'receipts/u/1.jpg',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining("couldn't load the photo"), findsOneWidget);
    expect(find.text('Read by Penny'), findsOneWidget);
  });

  testWidgets('tab bar reports taps on tabs and Add', (tester) async {
    int? tab;
    var added = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: PennyTabBar(
            currentIndex: 0,
            onTap: (i) => tab = i,
            onAdd: () => added++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('History'));
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(tab, 1);
    expect(added, 1);
    await tester.pumpAndSettle();
  });
}
