import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/category.dart';
import '../../../data/models/transaction.dart';
import '../../shared-screen-components/shared_components.dart';
import 'amount_input.dart';
import 'transaction_form_controller.dart';

/// The fields of a transaction: Expense/Income, amount, category chips,
/// store, date and note. Used by the Transaction form and by Review.
class TransactionFields extends StatelessWidget {
  const TransactionFields({
    super.key,
    required this.controller,
    required this.categories,
    this.amountLabel = 'Amount',
    this.categoryHint,
    this.autofocusAmount = false,
  });

  final TransactionFormController controller;
  final List<Category> categories;
  final String amountLabel; // Review says "Total"
  final String? categoryHint; // Review says "Penny suggests Food"
  final bool autofocusAmount;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final shown = categories.where((c) => c.type == controller.type);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedToggle(
              options: const ['Expense', 'Income'],
              selectedIndex: controller.type == TransactionType.expense ? 0 : 1,
              onChanged: (i) => controller.setType(
                  i == 0 ? TransactionType.expense : TransactionType.income),
            ),
            const SizedBox(height: AppSpacing.lg),
            AmountInput(
              controller: controller.amount,
              label: amountLabel,
              autofocus: autofocusAmount,
              help: _amountHelp(),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(child: Text('Category', style: AppText.fieldLabel)),
                if (categoryHint != null)
                  Text(
                    categoryHint!,
                    style: AppText.fieldLabel.copyWith(color: AppColors.pennyText),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final c in shown)
                  CategoryChip.category(
                    c,
                    selected: c.id == controller.categoryId,
                    onTap: () => controller.setCategory(c.id),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            PennyField(
              label: 'Store',
              controller: controller.merchant,
              hint: 'Where did you spend?',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.xl),
            _DateField(
              date: controller.date,
              onPicked: controller.setDate,
            ),
            const SizedBox(height: AppSpacing.xl),
            PennyField(
              label: 'Note (optional)',
              controller: controller.note,
              hint: 'Add a note',
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
          ],
        );
      },
    );
  }

  String _amountHelp() {
    if (!controller.hasAmount) return 'Type the amount you paid';
    if (controller.categoryId == null) return 'Now pick a category';
    return 'Ready to save';
  }
}

/// The Date row. Tapping it opens the date picker.
class _DateField extends StatefulWidget {
  const _DateField({required this.date, required this.onPicked});

  final DateTime date;
  final ValueChanged<DateTime> onPicked;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  final _text = TextEditingController();

  @override
  Widget build(BuildContext context) {
    _text.text = _label(widget.date);
    return PennyField(
      label: 'Date',
      controller: _text,
      readOnly: true,
      showChevron: true,
      onTap: _pick,
    );
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.date.isAfter(now) ? now : widget.date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      // Keep the time of day so transactions on the same day stay in order.
      widget.onPicked(DateTime(picked.year, picked.month, picked.day,
          widget.date.hour, widget.date.minute));
    }
  }

  /// "Today", "Yesterday", or "Nov 18, 2026".
  static String _label(DateTime d) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(d);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return DateFormat('MMM d, y').format(d);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }
}
