import 'package:flutter/widgets.dart';

/// Curves and durations from the design's "Motion spec" board.
class AppMotion {
  AppMotion._();

  static const standard = Cubic(0.32, 0.72, 0, 1); // slides, sheets
  static const pop = Curves.easeOutBack; // pills, checks

  static const press = Duration(milliseconds: 100);
  static const small = Duration(milliseconds: 250);
  static const sheet = Duration(milliseconds: 380);

  /// True when the phone's "reduce motion" setting is on.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or zero when the person asked for less motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
