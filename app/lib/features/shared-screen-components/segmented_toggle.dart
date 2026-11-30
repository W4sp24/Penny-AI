import 'package:flutter/material.dart';

import '../../core/feedback/feels.dart';
import '../../core/theme/app_theme.dart';

/// The segmented control: a grey track with a white pill that slides to
/// the selected option. Used for Sign up / Log in, Spent / Income / Net,
/// and Expense / Income.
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
        color: onBrand ? Colors.white.withValues(alpha: 0.32) : AppColors.track,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Stack(
        children: [
          // -1 is the first option, 1 is the last.
          AnimatedAlign(
            alignment: Alignment(
              -1 + 2 * selectedIndex / (options.length - 1),
              0,
            ),
            duration: AppMotion.of(context, AppMotion.small),
            curve: AppMotion.standard,
            child: FractionallySizedBox(
              widthFactor: 1 / options.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      offset: Offset(0, 3),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < options.length; i++)
                Expanded(child: _segment(i)),
            ],
          ),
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
        onTap: () {
          if (!on) Feels.tap();
          onChanged(i);
        },
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Text(
            options[i],
            maxLines: 1,
            style: AppText.subheadline.copyWith(
              fontWeight: on ? FontWeight.w600 : FontWeight.w500,
              color: on || onBrand ? AppColors.ink : AppColors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
