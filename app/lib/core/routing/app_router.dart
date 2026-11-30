import 'dart:io';

import 'package:go_router/go_router.dart';

import '../../data/models/transaction.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/scan/screens/review_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';
import 'sheet_page.dart';

// Signed-out users never need a route of their own: the Dashboard ('/') shows
// the login screen until AuthCubit reports a signed-in user.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/transactions/new',
      // '?tell=1' opens it with the cursor in the Tell Penny box.
      pageBuilder: (context, state) => SheetPage(
        key: state.pageKey,
        child: TransactionScreen(
          tellPenny: state.uri.queryParameters['tell'] == '1',
        ),
      ),
    ),
    // Open with: context.push('/transactions/edit', extra: transaction)
    GoRoute(
      path: '/transactions/edit',
      pageBuilder: (context, state) => SheetPage(
        key: state.pageKey,
        child: TransactionScreen(existing: state.extra as Transaction?),
      ),
    ),
    // Only shown when camera access is off; "Scan receipt" buttons open the
    // camera directly (features/scan/receipt_capture.dart).
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    // Opened with the photo: context.push('/review', extra: file)
    GoRoute(
      path: '/review',
      pageBuilder: (context, state) {
        final photo = state.extra;
        return SheetPage(
          key: state.pageKey,
          child: photo is File
              ? ReviewScreen(photo: photo)
              : const ScanScreen(),
        );
      },
    ),
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
  ],
);
