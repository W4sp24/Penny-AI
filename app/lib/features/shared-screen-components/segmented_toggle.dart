import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

/// The v4 segmented control: a grey track with a white pill on the
/// selected option. Used for Sign up / Log in, List / Calendar,
/// Spent / Income / Net, and Expense / Income.
///
/// [onBrand] gives the see-through track used on the green hero card.
class SegmentedToggle extends StatelessWidget {
  const SegmentedToggle({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.onBrand = false,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.minTap,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: onBrand ? Colors.white.withValues(alpha: 0.4) : AppColors.hairline,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(child: _segment(i)),
        ],
      ),
    );
  }

  Widget _segment(int i) {
    final on = i == selectedIndex;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () => onChanged(i),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: on
                ? const [
                    BoxShadow(
                        color: Color(0x2E101828),
                        offset: Offset(0, 1),
                        blurRadius: 3),
                  ]
                : null,
          ),
          child: Text(
            options[i],
            style: AppText.subheadline.copyWith(
              fontWeight: on ? FontWeight.w600 : FontWeight.w500,
              color: on || onBrand ? AppColors.ink : const Color(0xFF364152),
            ),
          ),
        ),
      ),
    );
  }
}
