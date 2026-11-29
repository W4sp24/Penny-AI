import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// The bottom tab bar (v4 "TabBar"): Budget, Scan, Add and History.
///
/// Budget and History are real tabs: [currentIndex] is 0 for Budget and
/// 1 for History, and [onTap] gets that same number back.
/// Scan and Add are shortcuts: they open their screen on top
/// ([onScan], [onAdd]) and never show as selected.
/// Login and Review have no tab: Login shows when signed out, and Review
/// opens after a photo is taken in Scan.
class PennyTabBar extends StatelessWidget {
  const PennyTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onScan,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onScan;
  final VoidCallback onAdd;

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
            _item('Budget', Icons.account_balance_wallet_outlined,
                selected: currentIndex == 0, onTap: () => onTap(0)),
            _item('Scan', Icons.document_scanner_outlined,
                selected: false, onTap: onScan),
            _item('Add', Icons.add_circle_outline_rounded,
                selected: false, onTap: onAdd),
            _item('History', Icons.history_rounded,
                selected: currentIndex == 1, onTap: () => onTap(1)),
          ],
        ),
      ),
    );
  }

  Widget _item(String label, IconData icon,
      {required bool selected, required VoidCallback onTap}) {
    final color = selected ? AppColors.link : AppColors.inkTertiary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppText.caption2.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
