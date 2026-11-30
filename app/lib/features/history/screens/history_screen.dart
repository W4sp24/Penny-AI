import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_config.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../categories/categories_cubit.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../scan/receipt_capture.dart';
import '../../shared-screen-components/shared_components.dart';
import '../../transactions/bloc/transactions_bloc.dart';
import '../../transactions/widgets/transaction_form_controller.dart';
import '../widgets/receipt_sheet.dart';

/// Screen 3, the History tab: search, category chips, and
/// the month's transactions grouped by day. Swipe a row left to delete it,
/// with Undo on the snackbar. Rows with a receipt open it in a half sheet.
///
/// It shows the month picked on the Budget tab, so it needs the
/// DashboardBloc and CategoriesCubit from the Dashboard screen above it.
/// Search and the chips only filter what is already loaded, so they live
/// in this screen's state.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TransactionBloc(
        transactionRepository: context.read<TransactionRepository>(),
        baseCurrency: AppConfig.baseCurrency,
      ),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final _search = TextEditingController();

  /// Selected chip: null means "All".
  String? _categoryId;

  /// Rows swiped away but not yet gone from Firestore's list. They must
  /// leave the screen at once, or Flutter complains about the Dismissible.
  final _hidden = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _delete(Transaction txn) {
    setState(() => _hidden.add(txn.id));
    context.read<TransactionBloc>().add(TransactionDeleteRequested(txn));
  }

  void _edit(Transaction txn) =>
      context.push('/transactions/edit', extra: txn);

  /// Rows with a receipt open the half sheet first.
  Future<void> _openReceipt(
      Transaction txn, String title, String categoryName) async {
    FocusScope.of(context).unfocus();
    final action = await showReceiptSheet(
      context,
      txn: txn,
      title: title,
      categoryName: categoryName,
    );
    if (!mounted) return;
    if (action == ReceiptSheetAction.delete) _delete(txn);
    if (action == ReceiptSheetAction.edit) _edit(txn);
  }

  /// Saves the deleted transaction again under the same id.
  void _undo(Transaction txn) {
    setState(() => _hidden.remove(txn.id));
    context.read<TransactionBloc>().add(TransactionSaveRequested(
          type: txn.type,
          amountText: TransactionFormController.amountTextFor(txn.amount.minor),
          categoryId: txn.categoryId,
          merchant: txn.merchant,
          note: txn.note,
          date: txn.date,
          id: txn.id,
          source: txn.source,
          receiptPath: txn.receiptPath,
        ));
  }

  void _onTransactionState(BuildContext context, TransactionState state) {
    final messenger = ScaffoldMessenger.of(context);
    if (state is TransactionDeleted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _undo(state.transaction),
          ),
        ));
    } else if (state is TransactionFailure) {
      setState(_hidden.clear);
      messenger.showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _categoryId = null);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>();
    return BlocListener<TransactionBloc, TransactionState>(
      listener: _onTransactionState,
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: ListView(
              // Room for the tab bar, which floats over the list.
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const PennyNavBar(title: 'History'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _body(context, state, categories),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _body(
      BuildContext context, DashboardState state, CategoriesCubit categories) {
    final month = DateFormat('MMMM y').format(state.month);
    final monthLine = Padding(
      padding: const EdgeInsets.only(left: 6, top: 4, bottom: 12),
      child: Text(
        'Showing $month. Change the month on the Budget tab.',
        style: AppText.footnote.copyWith(color: AppColors.inkSecondary),
      ),
    );

    if (state.status == DashboardStatus.loading) {
      return [
        monthLine,
        const Padding(
          padding: EdgeInsets.only(top: 64),
          child: Center(child: CircularProgressIndicator(color: AppColors.green)),
        ),
      ];
    }
    if (state.status == DashboardStatus.failure) {
      return [
        monthLine,
        PennyBanner(
          tone: BannerTone.error,
          title: "Penny couldn't load your history",
          body: 'Check your connection, then try again.',
          actionLabel: 'Try again',
          onAction: () => context
              .read<DashboardBloc>()
              .add(DashboardMonthChanged(state.month)),
        ),
      ];
    }

    final all =
        state.transactions.where((t) => !_hidden.contains(t.id)).toList();
    if (all.isEmpty) {
      return [
        monthLine,
        GroupedCard(children: [
          EmptyState(
            icon: Icons.receipt_long_rounded,
            penny: true,
            title: 'No purchases yet',
            body: 'Your history fills up as you scan receipts or add '
                'purchases. Penny groups them by day for you.',
            primaryLabel: 'Scan a receipt',
            primaryIcon: Icons.document_scanner_outlined,
            onPrimary: () => captureReceipt(context),
            secondaryLabel: 'Add one by hand',
            onSecondary: () => context.push('/transactions/new'),
          ),
        ]),
      ];
    }

    final shown = all.where((t) => _matches(t, categories)).toList();
    return [
      monthLine,
      SearchField(
        label: 'Search transactions',
        controller: _search,
        hint: 'Search store or note',
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.md),
      _chips(all, categories),
      const SizedBox(height: AppSpacing.xl),
      if (shown.isEmpty)
        GroupedCard(children: [
          EmptyState(
            icon: Icons.search_rounded,
            title: 'No matches',
            body: 'Nothing this month matches your search or category.',
            secondaryLabel: 'Show everything',
            onSecondary: _clearFilters,
          ),
        ])
      else
        for (final day in _groupByDay(shown)) ..._dayGroup(context, day, categories),
    ];
  }

  bool _matches(Transaction txn, CategoriesCubit categories) {
    if (_categoryId != null && txn.categoryId != _categoryId) return false;
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    final name = categories.byId(txn.categoryId)?.name ?? '';
    return '${txn.merchant} ${txn.note} $name'.toLowerCase().contains(query);
  }

  /// "All" plus one chip for each category used this month.
  Widget _chips(List<Transaction> all, CategoriesCubit categories) {
    final used = <Category>[];
    for (final txn in all) {
      final c = categories.byId(txn.categoryId);
      if (c != null && !used.contains(c)) used.add(c);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          CategoryChip(
            label: 'All',
            selected: _categoryId == null,
            onTap: () => setState(() => _categoryId = null),
          ),
          for (final c in used) ...[
            const SizedBox(width: AppSpacing.sm),
            CategoryChip.category(
              c,
              selected: _categoryId == c.id,
              onTap: () => setState(() => _categoryId = c.id),
            ),
          ],
        ],
      ),
    );
  }

  /// Newest day first; the repository already sorts newest first.
  List<List<Transaction>> _groupByDay(List<Transaction> list) {
    final groups = <List<Transaction>>[];
    for (final txn in list) {
      if (groups.isNotEmpty && DateUtils.isSameDay(groups.last.first.date, txn.date)) {
        groups.last.add(txn);
      } else {
        groups.add([txn]);
      }
    }
    return groups;
  }

  List<Widget> _dayGroup(
      BuildContext context, List<Transaction> day, CategoriesCubit categories) {
    final spent = day
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (sum, t) => sum + t.baseAmount.minor);
    return [
      SectionHeader(
        title: _dayLabel(day.first.date),
        trailingText: spent > 0
            ? '${Money(spent, AppConfig.baseCurrency)} spent'
            : null,
        small: true,
      ),
      const SizedBox(height: AppSpacing.sm),
      GroupedCard(children: [
        for (var i = 0; i < day.length; i++)
          _row(context, day[i], categories, i < day.length - 1),
      ]),
      const SizedBox(height: 22),
    ];
  }

  Widget _row(BuildContext context, Transaction txn, CategoriesCubit categories,
      bool separator) {
    final category = categories.byId(txn.categoryId);
    final categoryName = category?.name ?? 'Other';
    final title = txn.merchant.trim().isNotEmpty
        ? txn.merchant.trim()
        : txn.note.trim().isNotEmpty
            ? txn.note.trim()
            : categoryName;
    return TxnRow(
      leading: category == null
          ? const IconTile(icon: Icons.category_outlined, color: AppColors.inkSecondary)
          : IconTile.category(category),
      title: title,
      meta: txn.receiptPath != null ? '$categoryName · Receipt saved' : categoryName,
      amount: txn.amount.toString(),
      hasReceipt: txn.receiptPath != null,
      isIncome: txn.type == TransactionType.income,
      showSeparator: separator,
      onTap: () => txn.receiptPath == null
          ? _edit(txn)
          : _openReceipt(txn, title, categoryName),
      onDelete: () => _delete(txn),
      dismissId: txn.id,
    );
  }

  /// "Today, Nov 29", "Yesterday, Nov 28" or "Monday, Nov 23".
  static String _dayLabel(DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(date);
    final short = DateFormat('MMM d').format(date);
    if (day == today) return 'Today, $short';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday, $short';
    return '${DateFormat('EEEE').format(date)}, $short';
  }
}
