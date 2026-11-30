import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/transaction.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../shared-screen-components/shared_components.dart';

enum ReceiptSheetAction { edit, delete }

/// Opens the half sheet for a transaction that has a receipt photo. Returns
/// the button the person tapped, or null if they closed it.
Future<ReceiptSheetAction?> showReceiptSheet(
  BuildContext context, {
  required Transaction txn,
  required String title,
  required String categoryName,
}) {
  return showModalBottomSheet<ReceiptSheetAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    barrierColor: AppColors.ink.withValues(alpha: 0.42),
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    sheetAnimationStyle: AnimationStyle(
      curve: AppMotion.standard,
      duration: AppMotion.of(context, AppMotion.sheet),
      reverseDuration: AppMotion.of(context, AppMotion.small),
    ),
    builder: (context) =>
        ReceiptSheet(txn: txn, title: title, categoryName: categoryName),
  );
}

/// The half sheet itself: what was bought, the receipt photo (tap it to
/// zoom), where it came from, and Delete / Edit.
class ReceiptSheet extends StatefulWidget {
  const ReceiptSheet({
    super.key,
    required this.txn,
    required this.title,
    required this.categoryName,
  });

  final Transaction txn;
  final String title;
  final String categoryName;

  @override
  State<ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<ReceiptSheet> {
  // Loaded once, not on every rebuild.
  late final Future<Uint8List> _photo =
      context.read<AiRepository>().loadReceipt(widget.txn.receiptPath!);

  @override
  Widget build(BuildContext context) {
    final txn = widget.txn;
    final income = txn.type == TransactionType.income;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppText.title2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${widget.categoryName} · '
                          '${DateFormat('MMM d, y').format(txn.date)}',
                          style: AppText.subheadline.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    income ? '+${txn.amount}' : txn.amount.toString(),
                    style: AppText.title1.copyWith(
                      fontFeatures: AppText.tabular,
                      color: income ? AppColors.link : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _photoCard(),
                  if (txn.source == TransactionSource.scan) ...[
                    const SizedBox(height: 14),
                    const Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _Pill(
                          label: 'Saved from a scan',
                          icon: Icons.check_rounded,
                          color: AppColors.greenSoftText,
                          background: AppColors.greenSoft,
                        ),
                        _Pill(
                          label: 'Read by Penny',
                          color: AppColors.pennyText,
                          background: AppColors.pennySoft,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        flex: 10,
                        child: PennyButton(
                          label: 'Delete',
                          variant: PennyButtonVariant.destructive,
                          onPressed: () => Navigator.of(
                            context,
                          ).pop(ReceiptSheetAction.delete),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 14,
                        child: PennyButton(
                          label: 'Edit transaction',
                          onPressed: () => Navigator.of(
                            context,
                          ).pop(ReceiptSheetAction.edit),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoCard() {
    return Container(
      height: 280,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cameraPanel,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: FutureBuilder<Uint8List>(
        future: _photo,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _PhotoMessage(
              "Penny couldn't load the photo. Check your connection.",
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.green),
            );
          }
          final image = MemoryImage(snapshot.data!);
          return Semantics(
            button: true,
            label: 'Receipt photo, tap to zoom',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => showReceiptViewer(context, image),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 18, 40, 0),
                    child: Image(
                      image: image,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, _, _) =>
                          const _PhotoMessage("Penny couldn't open the photo."),
                    ),
                  ),
                  const Positioned(
                    right: 12,
                    bottom: 12,
                    child: _Pill(
                      label: 'Tap to zoom',
                      icon: Icons.open_in_full_rounded,
                      color: Colors.white,
                      background: Color(0xB3141513),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PhotoMessage extends StatelessWidget {
  const _PhotoMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.onCameraMuted,
            size: 36,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.subheadline.copyWith(color: AppColors.onCameraMuted),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppText.footnote.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
