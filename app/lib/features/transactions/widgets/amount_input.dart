import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';

/// The big centered amount on the form, with a small pill that says what
/// is still missing ("Now pick a category", "Ready to save").
class AmountInput extends StatelessWidget {
  const AmountInput({
    super.key,
    required this.controller,
    required this.help,
    required this.ready,
    this.label = 'Amount',
  });

  final TextEditingController controller;
  final String help;
  final bool ready; // turns the pill green
  final String label;

  @override
  Widget build(BuildContext context) {
    // Long amounts shrink so they stay on one line.
    final length = controller.text.length;
    final size = length > 10
        ? 30.0
        : length > 7
            ? 42.0
            : 52.0;
    final style = AppText.amount.copyWith(
      fontSize: size,
      letterSpacing: -0.03 * size,
      fontFeatures: AppText.tabular,
    );
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          semanticsLabel: label,
          style: AppText.fieldLabel.copyWith(letterSpacing: 0.26),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '₱',
              style: AppText.title1.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.inkSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40),
                  child: Semantics(
                    label: label,
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      // Digits with at most one dot and two decimals.
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      style: style,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isCollapsed: true,
                        hintText: '0',
                        hintStyle: style.copyWith(
                          color: const Color(0xFF9AA4B2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: AppMotion.of(context, AppMotion.small),
          switchInCurve: AppMotion.pop,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Container(
            key: ValueKey(help),
            constraints: const BoxConstraints(minHeight: 26),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: ready ? AppColors.greenSoft : AppColors.track,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              help,
              style: AppText.footnote.copyWith(
                fontWeight: FontWeight.w600,
                color: ready ? AppColors.greenSoftText : AppColors.inkSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
