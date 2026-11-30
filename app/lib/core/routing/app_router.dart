import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/transaction.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/scan/screens/review_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';

/// Slides a screen up from the bottom with a fade, like a sheet rising
/// out of the Add button.
CustomTransitionPage<void> _riseUp(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

// Signed-out users never need a route of their own: the Dashboard ('/') shows
// the login screen until AuthCubit reports a signed-in user.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/transactions/new',
      pageBuilder: (context, state) =>
          _riseUp(state, const TransactionScreen()),
    ),
    // Open with: context.push('/transactions/edit', extra: transaction)
    GoRoute(
      path: '/transactions/edit',
      builder: (context, state) =>
          TransactionScreen(existing: state.extra as Transaction?),
    ),
    // Only shown when camera access is off; "Scan receipt" buttons open the
    // camera directly (features/scan/receipt_capture.dart).
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    // Opened with the photo: context.push('/review', extra: file)
    GoRoute(
      path: '/review',
      pageBuilder: (context, state) {
        final photo = state.extra;
        return _riseUp(
          state,
          photo is File ? ReviewScreen(photo: photo) : const ScanScreen(),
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
