import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/feedback/feels.dart';
import '../../core/theme/app_theme.dart';

/// The bottom tab bar: Budget, a raised Add button in the middle, History.
/// The bar is frosted glass with a notch cut out around the Add button.
///
/// Budget and History are real tabs: [currentIndex] is 0 for Budget and
/// 1 for History, and [onTap] gets that same number back.
/// Add calls [onAdd], which opens the Add sheet (where Scan lives too).
class PennyTabBar extends StatelessWidget {
  const PennyTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  /// How far the Add button sticks out above the bar.
  static const _raise = 27.0;
  static const _tabsHeight = 49.0;

  void _select(int index) {
    if (index != currentIndex) Feels.tap();
    onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = max(MediaQuery.paddingOf(context).bottom, 12.0);
    return SizedBox(
      height: _raise + _tabsHeight + bottom,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned.fill(
            top: _raise,
            child: ClipPath(
              clipper: const _NotchClipper(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xD1F4FBF7),
                    border: Border(
                      top: BorderSide(color: AppColors.frostLine, width: 0.5),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: _raise,
            height: _tabsHeight,
            child: Row(
              children: [
                _TabItem(
                  label: 'Budget',
                  icon: Icons.account_balance_wallet_outlined,
                  selected: currentIndex == 0,
                  onTap: () => _select(0),
                ),
                const SizedBox(width: 110),
                _TabItem(
                  label: 'History',
                  icon: Icons.history_rounded,
                  selected: currentIndex == 1,
                  onTap: () => _select(1),
                ),
              ],
            ),
          ),
          Positioned(
            top: _raise + 43,
            child: ExcludeSemantics(
              child: Text(
                'Add',
                style: AppText.caption2.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          _AddButton(onTap: onAdd),
        ],
      ),
    );
  }
}

/// The bar's shape: a rectangle with a round bite out of the top middle.
class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper();

  @override
  Path getClip(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect(Offset.zero & size),
    Path()..addOval(
      Rect.fromCircle(center: Offset(size.width / 2, 5), radius: 39),
    ),
  );

  @override
  bool shouldReclip(_NotchClipper old) => false;
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.link : AppColors.inkTertiary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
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
      ),
    );
  }
}

/// The round green Add button. It shrinks while pressed and springs back;
/// its plus turns into a close mark as the Add sheet opens.
class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> {
  bool _pressed = false;

  void _handleTap() {
    Feels.pop();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    // Runs from 0 to 1 while another screen (the sheet) covers this one.
    final covered =
        ModalRoute.of(context)?.secondaryAnimation ?? kAlwaysDismissedAnimation;
    const plus = Icon(Icons.add_rounded, color: AppColors.ink, size: 34);
    return Semantics(
      button: true,
      label: 'Add transaction',
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: AppMotion.of(
            context,
            _pressed ? AppMotion.press : const Duration(milliseconds: 420),
          ),
          curve: _pressed ? Curves.easeOut : Curves.elasticOut,
          child: Container(
            width: 66,
            height: 66,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.addTop, AppColors.greenDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x4D00A86B),
                  offset: Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
            ),
            child: AppMotion.reduced(context)
                ? plus
                : RotationTransition(
                    // 135 degrees
                    turns: Tween(begin: 0.0, end: 0.375).animate(covered),
                    child: plus,
                  ),
          ),
        ),
      ),
    );
  }
}
