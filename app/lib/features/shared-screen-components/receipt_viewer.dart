import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Opens a receipt photo full screen. Pinch to zoom from 1x to 4x.
Future<void> showReceiptViewer(BuildContext context, ImageProvider image) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black,
    useSafeArea: false,
    builder: (context) => Stack(
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            maxScale: 4,
            child: Image(
              image: image,
              fit: BoxFit.contain,
              semanticLabel: 'Receipt photo',
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          right: 8,
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Close photo',
            icon: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0x66000000),
              child: Icon(
                Icons.close_rounded,
                size: 20,
                color: AppColors.surface,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
