import 'package:go_router/go_router.dart';

import '../../features/auth/screens/auth_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/quick_add/screens/quick_add_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/budgets/screens/budgets_screen.dart';
import '../../features/reports/screens/reports_screen.dart';

// TODO: redirect to /login when signed out (AuthBloc).
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const AuthScreen()),
    GoRoute(path: '/transactions/new', builder: (context, state) => const TransactionScreen()),
    GoRoute(path: '/scan', builder: (context, state) => const ScanScreen()),
    GoRoute(path: '/quick-add', builder: (context, state) => const QuickAddScreen()),
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/history', builder: (context, state) => const HistoryScreen()),
    GoRoute(path: '/budgets', builder: (context, state) => const BudgetScreen()),
    GoRoute(path: '/reports', builder: (context, state) => const ReportScreen()),
  ],
);
