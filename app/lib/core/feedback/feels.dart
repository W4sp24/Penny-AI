import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Small haptic + sound cues that make taps feel physical.
///
/// Call the one that matches the moment:
/// - [tap]: switching tabs, small toggles
/// - [pop]: the big Add button, opening the camera
/// - [success]: something was saved
/// - [error]: something failed
///
/// Sounds live in assets/sounds/ (generated, short and quiet). Haptics do
/// nothing on web or desktop, and every call is fire-and-forget, so a
/// missing speaker or plugin never breaks a screen.
class Feels {
  Feels._();

  /// Turn all sounds off (haptics stay on).
  static bool soundOn = true;

  static final _players = <String, AudioPlayer>{};

  // Widget tests have no audio plugin; skip sounds there.
  static final bool _inTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  static Future<void> _play(String name, double volume) async {
    if (!soundOn || _inTest) return;
    try {
      final player = _players.putIfAbsent(
        name,
        () => AudioPlayer()..setReleaseMode(ReleaseMode.stop),
      );
      await player.stop();
      await player.play(AssetSource('sounds/$name.wav'), volume: volume);
    } catch (_) {
      // Sound is a nice-to-have; ignore any playback problem.
    }
  }

  static void tap() {
    HapticFeedback.selectionClick();
    _play('tap', 0.35);
  }

  static void pop() {
    HapticFeedback.mediumImpact();
    _play('pop', 0.55);
  }

  static void success() {
    HapticFeedback.lightImpact();
    _play('success', 0.5);
  }

  static void error() {
    HapticFeedback.heavyImpact();
    _play('error', 0.45);
  }
}
