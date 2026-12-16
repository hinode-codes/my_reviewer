import 'dart:math' as math;

import 'package:my_reviewer/src/features/learn/models/question_srs_state.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class AnkiSm2Scheduler {
  const AnkiSm2Scheduler();

  static const double defaultEase = 2.5;
  static const double minEase = 1.3;

  static const int _minute = 1;
  static const int _hour = 60 * _minute;
  static const int _day = 24 * _hour;

  /// Learning / graduating intervals (in minutes) matching Anki defaults.
  static const int againStepMinutes = 10 * _minute;
  static const int hardNewMinutes = 12 * _hour;
  static const int goodFirstDayMinutes = 1 * _day;
  static const int goodSecondDayMinutes = 6 * _day;
  static const int easyNewMinutes = 4 * _day;

  /// Applies [rating] to [current] at [now] and returns the updated schedule.
  QuestionSrsState schedule(
    QuestionSrsState current,
    FlashcardRating rating, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final isNewOrLearning =
        current.state == SrsCardState.newCard ||
        current.state == SrsCardState.learning ||
        current.state == SrsCardState.relearning ||
        current.repetitions == 0;

    switch (rating) {
      case FlashcardRating.again:
        final wasGraduated =
            current.state == SrsCardState.review && current.repetitions > 0;
        return QuestionSrsState(
          questionId: current.questionId,
          state: wasGraduated ? SrsCardState.relearning : SrsCardState.learning,
          repetitions: 0,
          intervalMinutes: againStepMinutes,
          easeFactor: math.max(minEase, current.easeFactor - 0.20),
          lapses: wasGraduated ? current.lapses + 1 : current.lapses,
          dueAt: timestamp.add(const Duration(minutes: againStepMinutes)),
          lastReviewedAt: timestamp,
        );

      case FlashcardRating.hard:
        if (isNewOrLearning) {
          return QuestionSrsState(
            questionId: current.questionId,
            state: SrsCardState.learning,
            repetitions: 0,
            intervalMinutes: hardNewMinutes,
            easeFactor: math.max(minEase, current.easeFactor - 0.15),
            lapses: current.lapses,
            dueAt: timestamp.add(const Duration(minutes: hardNewMinutes)),
            lastReviewedAt: timestamp,
          );
        }

        final nextMinutes = math.max(
          _day,
          (current.intervalMinutes * 1.2).round(),
        );
        return QuestionSrsState(
          questionId: current.questionId,
          state: SrsCardState.review,
          repetitions: current.repetitions + 1,
          intervalMinutes: nextMinutes,
          easeFactor: math.max(minEase, current.easeFactor - 0.15),
          lapses: current.lapses,
          dueAt: timestamp.add(Duration(minutes: nextMinutes)),
          lastReviewedAt: timestamp,
        );

      case FlashcardRating.good:
        final int nextMinutes;
        if (current.repetitions == 0) {
          nextMinutes = goodFirstDayMinutes;
        } else if (current.repetitions == 1) {
          nextMinutes = goodSecondDayMinutes;
        } else {
          nextMinutes = math.max(
            current.intervalMinutes + _day,
            (current.intervalMinutes * current.easeFactor).round(),
          );
        }

        return QuestionSrsState(
          questionId: current.questionId,
          state: SrsCardState.review,
          repetitions: current.repetitions + 1,
          intervalMinutes: nextMinutes,
          easeFactor: current.easeFactor,
          lapses: current.lapses,
          dueAt: timestamp.add(Duration(minutes: nextMinutes)),
          lastReviewedAt: timestamp,
        );

      case FlashcardRating.easy:
        final int nextMinutes;
        if (current.repetitions == 0) {
          nextMinutes = easyNewMinutes;
        } else {
          final goodMinutes = current.repetitions == 1
              ? goodSecondDayMinutes
              : (current.intervalMinutes * current.easeFactor).round();
          nextMinutes = math.max(
            goodMinutes + _day,
            (current.intervalMinutes * current.easeFactor * 1.3).round(),
          );
        }

        return QuestionSrsState(
          questionId: current.questionId,
          state: SrsCardState.review,
          repetitions: current.repetitions + 1,
          intervalMinutes: nextMinutes,
          easeFactor: current.easeFactor + 0.15,
          lapses: current.lapses,
          dueAt: timestamp.add(Duration(minutes: nextMinutes)),
          lastReviewedAt: timestamp,
        );
    }
  }

  /// Returns preview interval labels for all 4 ratings to display on buttons.
  Map<FlashcardRating, String> previewIntervals(QuestionSrsState current) {
    final anchor = DateTime.now();
    return {
      for (final rating in FlashcardRating.values)
        rating: formatInterval(
          schedule(current, rating, now: anchor).intervalMinutes,
        ),
    };
  }

  /// Formats [minutes] into compact Anki-style duration text (`10m`, `12h`,
  /// `4d`, `1.5mo`, `1.2y`).
  static String formatInterval(int minutes) {
    if (minutes < _hour) {
      return '${math.max(1, minutes)}m';
    }
    if (minutes < _day) {
      return '${(minutes / _hour).round()}h';
    }
    final days = minutes / _day;
    if (days < 30) {
      return '${days.round()}d';
    }
    if (days < 365) {
      final months = days / 30;
      return months >= 10
          ? '${months.round()}mo'
          : '${months.toStringAsFixed(1)}mo';
    }
    final years = days / 365;
    return '${years.toStringAsFixed(1)}y';
  }
}
