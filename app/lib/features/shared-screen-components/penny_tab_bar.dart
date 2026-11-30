import 'package:flutter/material.dart';

import '../../core/feedback/feels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// The bottom tab bar: Budget, a raised Add button in the middle, History.
///
/// Budget and History are real tabs: [currentIndex] is 0 for Budget and
/// 1 for History, and [onTap] gets that same number back.
/// Add is the main action. It floats above the bar, pops when tapped and
/// calls [onAdd], which opens the Add screen (where Scan lives too).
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

  void _select(int index) {
    if (index != currentIndex) Feels.tap();
    onTap(index);
  }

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
        height: 56,
        child: Row(
          children: [
            _TabItem(
              label: 'Budget',
              icon: Icons.account_balance_wallet_outlined,
              selectedIcon: Icons.account_balance_wallet_rounded,
              selected: currentIndex == 0,
              onTap: () => _select(0),
            ),
            _AddButton(onTap: onAdd),
            _TabItem(
              label: 'History',
              icon: Icons.history_rounded,
              selectedIcon: Icons.history_rounded,
              selected: currentIndex == 1,
              onTap: () => _select(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.link : AppColors.inkTertiary;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // A soft pill grows behind the selected icon.
              AnimatedContainer(
                duration: _duration,
                curve: Curves.easeOutBack,
                width: selected ? 52 : 32,
                height: 28,
                decoration: BoxDecoration(
                  color: selected ? AppColors.greenSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: AnimatedScale(
                  scale: selected ? 1.08 : 1.0,
                  duration: _duration,
                  curve: Curves.easeOutBack,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      selected ? selectedIcon : icon,
                      key: ValueKey(selected),
                      color: color,
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: _duration,
                style: AppText.caption2.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The round green Add button that sits above the bar. Squishes on press,
/// springs back with a ripple ring, and plays the "pop".
class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton>
    with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _pressed = false;

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  void _handleTap() {
    Feels.pop();
    _ring.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    const size = 60.0;
    return Semantics(
      button: true,
      label: 'Add a transaction',
      excludeSemantics: true,
      child: SizedBox(
        width: 84,
        // The button is taller than the bar, so let it overflow upwards.
        child: OverflowBox(
          maxHeight: 100,
          child: Transform.translate(
            offset: const Offset(0, -14),
            child: GestureDetector(
              onTapDown: (_) => setState(() => _pressed = true),
              onTapCancel: () => setState(() => _pressed = false),
              onTapUp: (_) => setState(() => _pressed = false),
              onTap: _handleTap,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Ripple ring that expands and fades after a tap.
                  AnimatedBuilder(
                    animation: _ring,
                    builder: (context, _) {
                      final t = Curves.easeOut.transform(_ring.value);
                      if (_ring.value == 0 || _ring.value == 1) {
                        return const SizedBox(width: size, height: size);
                      }
                      return Container(
                        width: size + 28 * t,
                        height: size + 28 * t,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.green.withValues(
                              alpha: 0.55 * (1 - t),
                            ),
                            width: 3,
                          ),
                        ),
                      );
                    },
                  ),
                  AnimatedScale(
                    scale: _pressed ? 0.86 : 1.0,
                    duration: Duration(milliseconds: _pressed ? 90 : 420),
                    curve: _pressed ? Curves.easeOut : Curves.elasticOut,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.greenLight, AppColors.greenDark],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x5900A86B),
                            offset: Offset(0, 8),
                            blurRadius: 18,
                          ),
                        ],
                        border: Border.fromBorderSide(
                          BorderSide(color: Colors.white, width: 3),
                        ),
                      ),
                      child: AnimatedRotation(
                        turns: _pressed ? 0.125 : 0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
