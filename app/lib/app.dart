import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
import 'core/dev/demo_mode.dart'; // TEMPORARY-DEMO-MODE
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/ai_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/firebase_ai_repository.dart';
import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/firestore_category_repository.dart';
import 'data/repositories/firestore_transaction_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'features/auth/cubit/auth_cubit.dart';

/// iOS-style bounce at the end of a list instead of the Android 12 stretch.
class _BounceScrollBehavior extends MaterialScrollBehavior {
  const _BounceScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(decelerationRate: ScrollDecelerationRate.fast);
}

class PennyApp extends StatelessWidget {
  const PennyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The four repositories, shared by every screen. A BLoC gets one with
    // context.read<TransactionRepository>() and so on. Each is created the
    // first time something reads it.
    //
    // TEMPORARY-DEMO-MODE: while kDemoMode is true, each repository below is
    // swapped for an in-memory fake (see core/dev/demo_mode.dart), so the
    // app runs without Firebase, internet or a sign-in. Set it to false
    // before the real build.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              kDemoMode ? DemoAuthRepository() : FirebaseAuthRepository(),
        ),
        RepositoryProvider<TransactionRepository>(
          create: (_) => kDemoMode
              ? DemoTransactionRepository()
              : FirestoreTransactionRepository(
                  baseCurrency: AppConfig.baseCurrency,
                ),
        ),
        RepositoryProvider<CategoryRepository>(
          create: (_) => kDemoMode
              ? DemoCategoryRepository()
              : FirestoreCategoryRepository(),
        ),
        RepositoryProvider<AiRepository>(
          create: (_) =>
              kDemoMode ? DemoAiRepository() : FirebaseAiRepository(),
        ),
      ],
      // Above MaterialApp.router so every route, and later the router's
      // redirect, reads the same AuthCubit.
      child: BlocProvider<AuthCubit>(
        create: (context) => AuthCubit(context.read<AuthRepository>()),
        child: MaterialApp.router(
          title: 'Penny AI',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          // The dark edge seen behind a raised sheet.
          builder: (context, child) =>
              ColoredBox(color: AppColors.ink, child: child),
          scrollBehavior: const _BounceScrollBehavior(),
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
