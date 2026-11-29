import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// The bottom tab bar (v4 "TabBar"), cut down to our two tabs:
/// 0 = Budget (Dashboard), 1 = History. Scan lives in the nav bar and on
/// the Dashboard's "Scan a receipt" button instead.
///
/// Use it as `Scaffold(bottomNavigationBar: PennyTabBar(...))`, or inside
/// a go_router ShellRoute.
class PennyTabBar extends StatelessWidget {
  const PennyTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _tabs = [
    (label: 'Budget', icon: Icons.account_balance_wallet_outlined),
    (label: 'History', icon: Icons.history_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.only(left: 8, right: 8, bottom: bottom),
      decoration: const BoxDecoration(
        color: Color(0xF0F4FBF7), // translucent mint like v4
        border: Border(top: BorderSide(color: AppColors.separator)),
      ),
      child: SizedBox(
        height: 49,
        child: Row(
          children: [
            for (var i = 0; i < _tabs.length; i++)
              Expanded(child: _tab(i)),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i) {
    final on = i == currentIndex;
    final color = on ? AppColors.link : AppColors.inkTertiary;
    return Semantics(
      button: true,
      selected: on,
      child: InkResponse(
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_tabs[i].icon, color: color, size: 26),
            const SizedBox(height: 2),
            Text(
              _tabs[i].label,
              style: AppText.caption2.copyWith(
                color: color,
                fontWeight: on ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
