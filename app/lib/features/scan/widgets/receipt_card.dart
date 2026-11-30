import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// The card on top of Review: the scanned photo (tap to enlarge), Retake,
/// and a violet line from Penny.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({
    super.key,
    required this.photo,
    required this.wasRead,
    required this.onRetake,
  });

  final File photo;

  /// False when Penny couldn't read it.
  final bool wasRead;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final image = FileImage(photo);
    return GroupedCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Enlarge the receipt photo',
                child: GestureDetector(
                  onTap: () => showReceiptViewer(context, image),
                  child: Container(
                    width: 52,
                    height: 66,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E6DD),
                      borderRadius: BorderRadius.circular(6),
                      image: DecorationImage(
                        image: ResizeImage(image, width: 200),
                        fit: BoxFit.cover,
                        onError: (_, _) {}, // keeps the plain paper color
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x330B1F17),
                          offset: Offset(0, 6),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wasRead ? 'Receipt scanned' : 'Receipt photo',
                      style: AppText.headline,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      wasRead
                          ? 'Penny read what it could find.'
                          : 'Type the details in below.',
                      style: AppText.subheadline.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onRetake,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.link,
                  minimumSize: const Size(
                    AppSpacing.minTap,
                    AppSpacing.minTap,
                  ),
                  textStyle: AppText.subheadline.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Retake'),
              ),
            ],
          ),
        ),
        if (wasRead)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.pennySoft,
              border: Border(
                top: BorderSide(color: AppColors.pennyEdge, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                const IconTile.penny(size: 22),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Penny filled this in. Check it, then save.',
                    style: AppText.footnote.copyWith(
                      color: AppColors.pennyText,
                      fontWeight: FontWeight.w600,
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
