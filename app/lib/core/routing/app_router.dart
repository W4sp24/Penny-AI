import 'dart:io';

import 'package:go_router/go_router.dart';

import '../../data/models/transaction.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/scan/screens/review_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';

// Signed-out users never need a route of their own: the Dashboard ('/') shows
// the login screen until AuthCubit reports a signed-in user.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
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
