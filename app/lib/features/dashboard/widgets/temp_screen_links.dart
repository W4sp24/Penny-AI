// TEMPORARY: delete this file once the real Dashboard and navigation exist.
// It only gives quick buttons to open screens 4, 5 and 6 (mike's screens)
// while they are being tested. Nothing else in the app uses it, so removing
// it means deleting this file and the one TempScreenLinks() line in
// dashboard_screen.dart.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/money/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/transaction.dart';
import '../../shared-screen-components/shared_components.dart';

class TempScreenLinks extends StatelessWidget {
  const TempScreenLinks({super.key});

  /// A made-up transaction so the Edit screen has something to show.
  /// It is not in Firestore, so saving or deleting it may fail.
  static final _sample = Transaction(
    id: 'temp-sample',
    type: TransactionType.expense,
    amount: Money(18000, AppConfig.baseCurrency),
    baseAmount: Money(18000, AppConfig.baseCurrency),
    fxDate: '2026-11-29',
    categoryId: 'food',
    merchant: 'Jollibee',
    note: 'Sample only',
    date: DateTime(2026, 11, 29),
    receiptPath: 'receipts/sample.jpg',
  );

  /// Picks a photo from the gallery and opens Review with it, so Review
  /// can be tested on an emulator without a camera.
  Future<void> _reviewFromGallery(BuildContext context) async {
    final photo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (photo == null || !context.mounted) return;
    context.push('/review', extra: File(photo.path));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PennyBanner(
          tone: BannerTone.warning,
          title: 'Temporary buttons',
          body: 'These buttons are only for testing screens 4, 5 and 6 '
              'until the real Dashboard is built. Delete them anytime: '
              'remove TempScreenLinks() from dashboard_screen.dart and '
              'delete dashboard/widgets/temp_screen_links.dart.',
        ),
        const SizedBox(height: AppSpacing.md),
        PennyButton(
          label: 'Screen 4: New transaction',
          icon: Icons.add_rounded,
          variant: PennyButtonVariant.secondary,
          onPressed: () => context.push('/transactions/new'),
        ),
        const SizedBox(height: AppSpacing.sm),
        PennyButton(
          label: 'Screen 4: Edit transaction (sample)',
          icon: Icons.edit_outlined,
          variant: PennyButtonVariant.secondary,
          onPressed: () => context.push('/transactions/edit', extra: _sample),
        ),
        const SizedBox(height: AppSpacing.sm),
        PennyButton(
          label: 'Screen 5: Scan receipt',
          icon: Icons.document_scanner_outlined,
          variant: PennyButtonVariant.secondary,
          onPressed: () => context.push('/scan'),
        ),
        const SizedBox(height: AppSpacing.sm),
        PennyButton(
          label: 'Screen 6: Review (pick a photo)',
          icon: Icons.photo_library_outlined,
          variant: PennyButtonVariant.secondary,
          onPressed: () => _reviewFromGallery(context),
        ),
      ],
    );
  }
}
