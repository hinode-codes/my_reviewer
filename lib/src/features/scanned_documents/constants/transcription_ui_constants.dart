import 'package:flutter/widgets.dart';

abstract final class TranscriptionUiConstants {
  // Spacing & Padding
  static const EdgeInsets contentPadding = EdgeInsets.fromLTRB(20, 20, 20, 96);
  static const EdgeInsets barPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  );
  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 6,
  );
  static const EdgeInsets viewPadding = EdgeInsets.all(24);
  static const EdgeInsets bannerPadding = EdgeInsets.all(14);

  static const double chipGap = 8;
  static const double iconTextGap = 6;
  static const double bannerRadius = 12;
  static const double chipRadius = 20;
  static const double streamingCursorWidth = 8;
  static const double streamingCursorRadius = 2;
  static const double streamingCursorFallbackHeight = 16;
  // Typography & Icons
  static const double transcriptionLineHeight = 1.65;
  static const double chipIconSize = 15;
  static const double statusIconSize = 32;
  static const double emptyIconSize = 36;
  static const double bannerIconSize = 22;
  static const double retrySpacing = 16;
  // Scroll & Animations
  static const double autoScrollThresholdPx = 48;
  static const Duration autoScrollDuration = Duration(milliseconds: 120);
  static const Duration stateSwitchDuration = Duration(milliseconds: 200);
  static const Duration cursorBlinkDuration = Duration(milliseconds: 530);
  static const Duration skeletonPulseDuration = Duration(milliseconds: 900);
}
