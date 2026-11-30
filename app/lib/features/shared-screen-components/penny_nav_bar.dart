import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The big title at the top of a tab (Budget, History), with an optional
/// round profile button. It adds the status-bar padding itself.
class PennyNavBar extends StatelessWidget {
  const PennyNavBar({
    super.key,
    required this.title,
    this.avatarLetter,
    this.onAvatar,
  });

  final String title;
  final String? avatarLetter;
  final VoidCallback? onAvatar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        0,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppText.largeTitle),
              ),
            ),
            if (avatarLetter != null) _Avatar(avatarLetter!, onAvatar),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.letter, this.onTap);

  final String letter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Account',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: AppSpacing.minTap,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A3A2E), AppColors.ink],
                ),
                boxShadow: [
                  BoxShadow(color: Color(0xB3FFFFFF), spreadRadius: 2),
                ],
              ),
              child: Text(
                letter.toUpperCase(),
                style: AppText.callout.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
