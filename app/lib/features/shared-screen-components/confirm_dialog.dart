import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// Shows the v4 alert (an iOS-style box with two buttons) and returns true
/// if the person tapped [confirmLabel].
///
/// ```dart
/// final ok = await showConfirmDialog(context,
///     title: 'Delete this transaction?',
///     message: "Kape Uno Café, ₱165. This can't be undone.",
///     confirmLabel: 'Delete', cancelLabel: 'Keep it', destructive: true);
/// ```
///
/// Pass `cancelLabel: null` for a one-button alert (e.g. "Please log in
/// again").
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.ink.withValues(alpha: 0.4),
    builder: (context) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
  return result ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: Color(0xFFD9DEE5));
    return Dialog(
      backgroundColor: const Color(0xFFF9F9FB),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 270,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                children: [
                  Text(title,
                      style: AppText.headline, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(message,
                      style: AppText.footnote, textAlign: TextAlign.center),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(border: Border(top: line)),
              height: 44,
              child: Row(
                children: [
                  if (cancelLabel != null)
                    Expanded(
                      child: _AlertButton(
                        label: cancelLabel!,
                        color: AppColors.link,
                        bold: false,
                        onTap: () => Navigator.of(context).pop(false),
                      ),
                    ),
                  if (cancelLabel != null)
                    const VerticalDivider(width: 1, color: Color(0xFFD9DEE5)),
                  Expanded(
                    child: _AlertButton(
                      label: confirmLabel,
                      color: destructive ? AppColors.dangerText : AppColors.link,
                      bold: true,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertButton extends StatelessWidget {
  const _AlertButton({
    required this.label,
    required this.color,
    required this.bold,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool bold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Center(
        child: Text(
          label,
          style: AppText.body.copyWith(
            color: color,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
