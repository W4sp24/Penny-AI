import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The "penny." wordmark, with a green coin as the full stop.
class PennyLogo extends StatelessWidget {
  const PennyLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final coin = size * 0.22;
    return Semantics(
      label: 'Penny',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            'penny',
            style: TextStyle(
              fontSize: size,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.06 * size,
              color: AppColors.ink,
            ),
          ),
          SizedBox(width: size * 0.1),
          // The coin is written like a letter so it rests on the baseline.
          Text.rich(
            WidgetSpan(
              alignment: PlaceholderAlignment.aboveBaseline,
              baseline: TextBaseline.alphabetic,
              child: Container(
                width: coin,
                height: coin,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.addTop, AppColors.greenPressed],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
