import 'package:flutter/services.dart';

/// Centralized tactile feedback helpers used across AnvX controls.
class AppHaptics {
  AppHaptics._();

  static void tap() => HapticFeedback.lightImpact();

  static void select() => HapticFeedback.selectionClick();

  static void medium() => HapticFeedback.mediumImpact();

  static void heavy() => HapticFeedback.heavyImpact();

  static void vibrate() => HapticFeedback.vibrate();
}
