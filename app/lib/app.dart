import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_config.dart';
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

class PennyApp extends StatelessWidget {
  const PennyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // The four repositories, shared by every screen. A BLoC gets one with
    // context.read<TransactionRepository>() and so on. Each is created the
    // first time something reads it.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => FirebaseAuthRepository(),
        ),
        RepositoryProvider<TransactionRepository>(
          create: (_) => FirestoreTransactionRepository(
            baseCurrency: AppConfig.baseCurrency,
          ),
        ),
        RepositoryProvider<CategoryRepository>(
          create: (_) => FirestoreCategoryRepository(),
        ),
        RepositoryProvider<AiRepository>(
          create: (_) => FirebaseAiRepository(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Penny AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
      ),
    );
  }
}
