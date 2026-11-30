import 'package:flutter/cupertino.dart';

import '../theme/app_spacing.dart';

/// A go_router page shown as an iOS sheet: it slides up, the screen behind
/// is pushed back, and dragging it down closes it. Flutter's own
/// CupertinoSheetRoute does the work.
///
/// A list with `primary: true` inside [child] shares the drag: pulling it
/// down from its top closes the sheet.
class SheetPage extends Page<void> {
  const SheetPage({required super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) {
    return CupertinoSheetRoute<void>(
      settings: this,
      scrollableBuilder: (context, controller) => PrimaryScrollController(
        controller: controller,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
          child: child,
        ),
      ),
    );
  }
}
