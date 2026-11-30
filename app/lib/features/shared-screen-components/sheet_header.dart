import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The small grey bar at the top of every sheet.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: const Color(0x4D3C3C43),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// Drag handle, centered title and a round close button.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHandle(),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(title, style: AppText.headline),
              Positioned(
                right: 4,
                child: IconButton(
                  onPressed: onClose,
                  tooltip: 'Close',
                  icon: const CircleAvatar(
                    radius: 15,
                    backgroundColor: AppColors.track,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
