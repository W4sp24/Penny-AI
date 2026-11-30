import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../../data/models/transaction.dart';
import '../../shared-screen-components/shared_components.dart';
import 'amount_input.dart';
import 'category_grid.dart';
import 'transaction_form_controller.dart';

/// The fields of a transaction: Expense/Income, amount, category grid,
/// store, date and note. Used by the Transaction form and by Review.
///
/// When Penny fills the form ([TransactionFormController.fills] goes up),
/// the amount, category and details rise in one after another.
class TransactionFields extends StatelessWidget {
  const TransactionFields({
    super.key,
    required this.controller,
    required this.categories,
    this.amountLabel = 'Amount',
    this.categoryHint,
  });

  final TransactionFormController controller;
  final List<Category> categories;
  final String amountLabel; // Review says "Total"
  final String? categoryHint; // Review says "Penny suggests Food"

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final shown =
            categories.where((c) => c.type == controller.type).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedToggle(
              options: const ['Expense', 'Income'],
              selectedIndex: controller.type == TransactionType.expense ? 0 : 1,
              onChanged: (i) => controller.setType(
                  i == 0 ? TransactionType.expense : TransactionType.income),
            ),
            const SizedBox(height: 22),
            _rise(
              0,
              AmountInput(
                controller: controller.amount,
                label: amountLabel,
                help: _amountHelp(),
                ready: controller.isComplete,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  Text(
                    'CATEGORY',
                    semanticsLabel: 'Category',
                    style: AppText.fieldLabel,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      categoryHint ?? '',
                      textAlign: TextAlign.end,
                      style: AppText.fieldLabel.copyWith(
                        color: AppColors.pennyText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _rise(
              1,
              CategoryGrid(
                categories: shown,
                selectedId: controller.categoryId,
                onSelected: controller.setCategory,
              ),
            ),
            const SizedBox(height: 22),
            _rise(
              2,
              FieldGroup(
                children: [
                  FieldRow(
                    label: 'Store',
                    controller: controller.merchant,
                    hint: 'Where did you spend?',
                    alignEnd: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                  ),
                  PickerRow(
                    label: 'Date',
                    value: _dateLabel(controller.date),
                    onTap: () => _pickDate(context),
                  ),
                  FieldRow(
                    label: 'Note',
                    controller: controller.note,
                    hint: 'Optional',
                    alignEnd: true,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Plays the entrance again each time Penny fills the form.
  Widget _rise(int order, Widget child) {
    return FadeSlideIn(
      key: ValueKey('$order-${controller.fills}'),
      delay: Duration(milliseconds: 60 * order),
      child: child,
    );
  }

  String _amountHelp() {
    if (!controller.hasAmount) return 'Type the amount';
    if (controller.categoryId == null) return 'Now pick a category';
    return 'Ready to save';
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final date = controller.date;
    final picked = await showDatePicker(
      context: context,
      initialDate: date.isAfter(now) ? now : date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      // Keep the time of day so transactions on the same day stay in order.
      controller.setDate(DateTime(
          picked.year, picked.month, picked.day, date.hour, date.minute));
    }
  }

  /// "Today", "Yesterday", or "Nov 18, 2026".
  static String _dateLabel(DateTime d) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(d);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return DateFormat('MMM d, y').format(d);
  }
}
