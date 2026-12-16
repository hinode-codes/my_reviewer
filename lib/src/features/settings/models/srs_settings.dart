import 'package:flutter/foundation.dart';

@immutable
class SrsSettings {
  const SrsSettings({
    this.startingEaseFactor = defaultStartingEaseFactor,
    this.graduatingIntervalDays = defaultGraduatingIntervalDays,
    this.intervalModifierPercent = defaultIntervalModifierPercent,
    this.maxIntervalDays = defaultMaxIntervalDays,
  });

  static const double defaultStartingEaseFactor = 2.5;
  static const double minStartingEaseFactor = 1.3;
  static const double maxStartingEaseFactor = 3.0;
  static const double startingEaseStep = 0.1;

  static const int defaultGraduatingIntervalDays = 1;
  static const int minGraduatingIntervalDays = 1;
  static const int maxGraduatingIntervalDays = 14;

  static const int defaultIntervalModifierPercent = 100;
  static const int minIntervalModifierPercent = 50;
  static const int maxIntervalModifierPercent = 200;
  static const int intervalModifierStep = 10;

  static const int defaultMaxIntervalDays = 365;
  static const int minMaxIntervalDays = 30;
  static const int maxMaxIntervalDays = 3650;
  static const int maxIntervalStep = 30;

  final double startingEaseFactor;
  final int graduatingIntervalDays;
  final int intervalModifierPercent;
  final int maxIntervalDays;
  int get graduatingIntervalMinutes =>
      graduatingIntervalDays * Duration.minutesPerDay;

  int get maxIntervalMinutes => maxIntervalDays * Duration.minutesPerDay;

  double get intervalModifierMultiplier => intervalModifierPercent / 100.0;

  SrsSettings copyWith({
    double? startingEaseFactor,
    int? graduatingIntervalDays,
    int? intervalModifierPercent,
    int? maxIntervalDays,
  }) {
    return SrsSettings(
      startingEaseFactor: startingEaseFactor ?? this.startingEaseFactor,
      graduatingIntervalDays:
          graduatingIntervalDays ?? this.graduatingIntervalDays,
      intervalModifierPercent:
          intervalModifierPercent ?? this.intervalModifierPercent,
      maxIntervalDays: maxIntervalDays ?? this.maxIntervalDays,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SrsSettings &&
          runtimeType == other.runtimeType &&
          startingEaseFactor == other.startingEaseFactor &&
          graduatingIntervalDays == other.graduatingIntervalDays &&
          intervalModifierPercent == other.intervalModifierPercent &&
          maxIntervalDays == other.maxIntervalDays;

  @override
  int get hashCode => Object.hash(
    startingEaseFactor,
    graduatingIntervalDays,
    intervalModifierPercent,
    maxIntervalDays,
  );
}
