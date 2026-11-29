import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/transaction.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../categories/categories_cubit.dart';
import '../../shared-screen-components/shared_components.dart';
import '../bloc/dashboard_bloc.dart';
import 'category_row.dart';
import 'hero_card.dart';
import 'month_picker.dart';

/// Screen 2, the Budget tab (v4 "Budget"): month picker, the green
/// Spent / Income / Net card, Scan, Penny's card, where the money went and
/// the most recent transactions.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.user, required this.onSeeAll});

  final AppUser user;

  /// Switches to the History tab.
  final VoidCallback onSeeAll;

  Future<void> _confirmLogOut(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out of Penny?',
      message: 'You are signed in as ${user.email}. '
          'Your transactions stay saved in your account.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<AuthBloc>().add(const AuthSignOutRequested());
    }
  }

  String get _avatarLetter {
    final name = user.displayName?.trim() ?? '';
    final source = name.isNotEmpty ? name : user.email;
    return source.isEmpty ? '?' : source[0];
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>();
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final bloc = context.read<DashboardBloc>();
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            PennyNavBar(
              title: 'Budget',
              large: true,
              icons: [
                NavBarIcon(
                  icon: Icons.document_scanner_outlined,
                  tooltip: 'Scan a receipt',
                  onPressed: () => context.push('/scan'),
                ),
                NavBarIcon(
                  icon: Icons.add_rounded,
                  tooltip: 'Add a transaction',
                  onPressed: () => context.push('/transactions/new'),
                ),
              ],
              avatarLetter: _avatarLetter,
              onAvatar: () => _confirmLogOut(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MonthPicker(
                    month: state.month,
                    onChanged: (m) => bloc.add(DashboardMonthChanged(m)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  switch (state.status) {
                    DashboardStatus.loading => const HeroCardLoading(),
                    DashboardStatus.failure => PennyBanner(
                        tone: BannerTone.error,
                        title: "Penny couldn't load this month",
                        body: 'Check your connection, then try again.',
                        actionLabel: 'Try again',
                        onAction: () =>
                            bloc.add(DashboardMonthChanged(state.month)),
                      ),
                    DashboardStatus.ready => HeroCard(
                        state: state,
                        topCategory: state.byCategory.isEmpty
                            ? null
                            : _name(categories, state.byCategory.first.categoryId),
                      ),
                  },
                  const SizedBox(height: AppSpacing.xl),
                  PennyButton(
                    label: 'Scan a receipt',
                    icon: Icons.document_scanner_outlined,
                    onPressed: () => context.push('/scan'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PennyBanner(
                    tone: BannerTone.penny,
                    title: 'Add with a sentence',
                    body: 'Type something like "lunch 180 at Jollibee" '
                        'and Penny fills in the form for you.',
                    actionLabel: 'Tell Penny',
                    onAction: () => context.push('/transactions/new'),
                  ),
                  if (state.status == DashboardStatus.ready)
                    ..._lists(context, state, categories),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _lists(
      BuildContext context, DashboardState state, CategoriesCubit categories) {
    if (state.transactions.isEmpty) {
      final month = DateFormat('MMMM').format(state.month);
      return [
        const SizedBox(height: AppSpacing.xl),
        GroupedCard(children: [
          EmptyState(
            icon: Icons.receipt_long_rounded,
            penny: true,
            title: 'Nothing logged in $month yet',
            body: 'Scan a receipt or add a purchase, and it shows up here.',
            primaryLabel: 'Scan a receipt',
            primaryIcon: Icons.document_scanner_outlined,
            onPrimary: () => context.push('/scan'),
            secondaryLabel: 'Add one by hand',
            onSecondary: () => context.push('/transactions/new'),
          ),
        ]),
      ];
    }

    final top = state.byCategory.take(5).toList();
    final recent = state.transactions.take(5).toList();
    return [
      if (top.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(
          title: 'Where it went',
          actionLabel: 'See all',
          onAction: onSeeAll,
        ),
        const SizedBox(height: AppSpacing.sm),
        GroupedCard(children: [
          for (var i = 0; i < top.length; i++)
            CategoryRow(
              category: categories.byId(top[i].categoryId),
              name: _name(categories, top[i].categoryId),
              minor: top[i].minor,
              share: state.spentMinor > 0 ? top[i].minor / state.spentMinor : 0,
              showSeparator: i < top.length - 1,
            ),
        ]),
      ],
      const SizedBox(height: AppSpacing.xl),
      SectionHeader(title: 'Recent', actionLabel: 'See all', onAction: onSeeAll),
      const SizedBox(height: AppSpacing.sm),
      GroupedCard(children: [
        for (var i = 0; i < recent.length; i++)
          _recentRow(context, recent[i], categories, i < recent.length - 1),
      ]),
    ];
  }

  Widget _recentRow(BuildContext context, Transaction txn,
      CategoriesCubit categories, bool separator) {
    final category = categories.byId(txn.categoryId);
    final categoryName = _name(categories, txn.categoryId);
    final title = txn.merchant.trim().isNotEmpty
        ? txn.merchant.trim()
        : txn.note.trim().isNotEmpty
            ? txn.note.trim()
            : categoryName;
    return TxnRow(
      leading: category == null
          ? const IconTile(icon: Icons.category_rounded, color: AppColors.inkSecondary)
          : IconTile.category(category),
      title: title,
      meta: '$categoryName · ${DateFormat('MMM d').format(txn.date)}',
      amount: txn.amount.toString(),
      hasReceipt: txn.receiptPath != null,
      isIncome: txn.type == TransactionType.income,
      showSeparator: separator,
      onTap: () => context.push('/transactions/edit', extra: txn),
    );
  }

  /// The category's name, or "Other" if it no longer exists.
  static String _name(CategoriesCubit categories, String id) =>
      categories.byId(id)?.name ?? 'Other';
}
