import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/dashboard_bloc.dart';

/// The green card at the top of the Dashboard (v4 "BudgetCard", without a
/// budget): the month's Spent, Income or Net, picked with the toggle.
class HeroCard extends StatefulWidget {
  const HeroCard({super.key, required this.state, required this.topCategory});

  final DashboardState state;

  /// Name of the category with the most spending, for the note line.
  final String? topCategory;

  @override
  State<HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<HeroCard> {
  int _view = 0; // 0 Spent, 1 Income, 2 Net

  static String _money(int minor) {
    final text = Money(minor.abs(), AppConfig.baseCurrency).toString();
    return minor < 0 ? '−$text' : text;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final monthName = DateFormat('MMMM').format(state.month);
    final (label, minor) = switch (_view) {
      0 => ('Spent in $monthName', state.spentMinor),
      1 => ('Income in $monthName', state.incomeMinor),
      _ => ('Net in $monthName', state.netMinor),
    };
    final count = state.transactions.length;

    return _GreenCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.subheadline.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _money(minor),
              style: AppText.largeTitle.copyWith(fontFeatures: AppText.tabular),
            ),
          ),
          Text(
            count == 1 ? '1 transaction' : '$count transactions',
            style: AppText.subheadline,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 20, color: AppColors.ink),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(_note(state), style: AppText.subheadline)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SegmentedToggle(
            options: const ['Spent', 'Income', 'Net'],
            selectedIndex: _view,
            onChanged: (i) => setState(() => _view = i),
            onBrand: true,
          ),
        ],
      ),
    );
  }

  String _note(DashboardState state) {
    if (state.transactions.isEmpty) {
      return 'Nothing logged yet. Scan a receipt to start.';
    }
    if (state.byCategory.isEmpty || widget.topCategory == null) {
      return 'No spending yet this month.';
    }
    final top = state.byCategory.first;
    return 'Most went to ${widget.topCategory}, '
        '${Money(top.minor, AppConfig.baseCurrency)}.';
  }
}

/// The same card while the month loads: pale green with grey bars.
class HeroCardLoading extends StatelessWidget {
  const HeroCardLoading({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.ink.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.small),
          ),
        );
    return Semantics(
      label: 'Loading this month',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFFA6F4C5),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(120, 16),
            const SizedBox(height: AppSpacing.md),
            bar(180, 36),
            const SizedBox(height: AppSpacing.md),
            bar(200, 16),
            const SizedBox(height: AppSpacing.xxl),
            bar(double.infinity, 44),
          ],
        ),
      ),
    );
  }
}

class _GreenCard extends StatelessWidget {
  const _GreenCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF19D48C), AppColors.green, AppColors.greenPressed],
          stops: [0, 0.45, 1],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x4700965F), offset: Offset(0, 12), blurRadius: 28),
          BoxShadow(color: Color(0x2E00965F), offset: Offset(0, 2), blurRadius: 6),
        ],
      ),
      child: child,
    );
  }
}
