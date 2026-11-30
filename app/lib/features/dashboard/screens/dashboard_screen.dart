import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_user.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/screens/auth_screen.dart';
import '../../categories/categories_cubit.dart';
import '../../history/screens/history_screen.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/home_tab.dart';

/// The app's home ("/"). It is also the sign-in gate:
/// - while Firebase is still checking the session, a short loading screen;
/// - signed out, the Login / Sign up screen;
/// - signed in, the Budget and History tabs, with the raised Add button
///   between them (Scan lives inside the Add screen).
///
/// Because it reacts to AuthCubit, signing in or logging out switches the
/// screen by itself, with no router change.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      // Rebuild only when the kind of state or the user changes, not on the
      // loading/error updates inside the login screen.
      buildWhen: (before, now) =>
          before.runtimeType != now.runtimeType ||
          (before is Authenticated &&
              now is Authenticated &&
              before.user.uid != now.user.uid),
      builder: (context, auth) {
        return switch (auth) {
          AuthInitial() => const _Splash(),
          Unauthenticated() => const AuthScreen(),
          // A new key per user so their data is loaded fresh.
          Authenticated(:final user) => _SignedInHome(
            key: ValueKey(user.uid),
            user: user,
          ),
        };
      },
    );
  }
}

/// Shown for a moment at launch, until AuthCubit knows who is signed in.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PennyLogo(size: 48),
            SizedBox(height: AppSpacing.xxl),
            CircularProgressIndicator(color: AppColors.green),
          ],
        ),
      ),
    );
  }
}

/// An IndexedStack (so each tab keeps its scroll position) that fades and
/// nudges the new tab in whenever [index] changes.
class _FadeIndexedStack extends StatefulWidget {
  const _FadeIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<_FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.small,
    value: 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.standard,
  );

  @override
  void didUpdateWidget(_FadeIndexedStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !AppMotion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.015),
          end: Offset.zero,
        ).animate(_curve),
        child: IndexedStack(index: widget.index, children: widget.children),
      ),
    );
  }
}

/// The Budget and History tabs. Both read the same DashboardBloc, so they
/// always show the same month.
class _SignedInHome extends StatefulWidget {
  const _SignedInHome({super.key, required this.user});

  final AppUser user;

  @override
  State<_SignedInHome> createState() => _SignedInHomeState();
}

class _SignedInHomeState extends State<_SignedInHome> {
  int _tab = 0;

  void _openTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              DashboardBloc(context.read<TransactionRepository>())
                ..add(const DashboardStarted()),
        ),
        BlocProvider(
          create: (context) =>
              CategoriesCubit(context.read<CategoryRepository>()),
        ),
      ],
      child: Scaffold(
        extendBody: true, // content shows through the frosted tab bar
        body: MintBackground(
          child: _FadeIndexedStack(
            index: _tab,
            children: [
              HomeTab(user: widget.user, onSeeAll: () => _openTab(1)),
              const HistoryScreen(),
            ],
          ),
        ),
        bottomNavigationBar: PennyTabBar(
          currentIndex: _tab,
          onTap: _openTab,
          onAdd: () => context.push('/transactions/new'),
        ),
      ),
    );
  }
}
