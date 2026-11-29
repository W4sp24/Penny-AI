import 'dart:io';

import 'package:go_router/go_router.dart';

import '../../data/models/transaction.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/scan/screens/review_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';

// TODO: redirect to /login when signed out (AuthBloc).
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),
    GoRoute(path: '/transactions/new', builder: (context, state) => const TransactionScreen()),
    // Open with: context.push('/transactions/edit', extra: transaction)
    GoRoute(
      path: '/transactions/edit',
      builder: (context, state) =>
          TransactionScreen(existing: state.extra as Transaction?),
    ),
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    // Scan opens this with the photo: context.push('/review', extra: file)
    GoRoute(
      path: '/review',
      builder: (context, state) {
        final photo = state.extra;
        return photo is File ? ReviewScreen(photo: photo) : const ScanScreen();
      },
    ),
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
  ],
);
