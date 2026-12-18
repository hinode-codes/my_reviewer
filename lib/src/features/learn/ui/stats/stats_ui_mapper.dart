import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/models/stats_card_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/segmented_outcome_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_badge.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class StatsUiMapper {
  const StatsUiMapper(this.colorScheme);

  final ColorScheme colorScheme;

  String deckTitle(String? rawName) {
    if (rawName == null || rawName.trim().isEmpty) {
      return t.learn.main.stats.deletedDeck;
    }
    return rawName;
  }

  Color outcomeColor(OutcomeKind kind) {
    return switch (kind) {
      OutcomeKind.correct => OutcomeColors.correct,
      OutcomeKind.skipped => OutcomeColors.skipped,
      OutcomeKind.incorrect => OutcomeColors.incorrect,
    };
  }

  IconData outcomeIcon(OutcomeKind kind) {
    return switch (kind) {
      OutcomeKind.correct => Icons.check_rounded,
      OutcomeKind.skipped => Icons.skip_next_rounded,
      OutcomeKind.incorrect => Icons.close_rounded,
    };
  }

  String outcomeLabel(OutcomeKind kind) {
    final labels = t.learn.main.stats.attemptDetail.questions;
    return switch (kind) {
      OutcomeKind.correct => labels.outcomeCorrect,
      OutcomeKind.skipped => labels.outcomeSkipped,
      OutcomeKind.incorrect => labels.outcomeIncorrect,
    };
  }

  String outcomeSemanticsLabel(OutcomeSegment segment) {
    return '${segment.count} ${outcomeLabel(segment.kind)}';
  }

  String deckTrackSemantics(OutcomeBreakdown breakdown) {
    return '${breakdown.pillPercent}% ${t.learn.main.stats.decks.avgScoreLabel}';
  }

  String attemptTrackSemantics(OutcomeBreakdown breakdown) {
    return '${breakdown.pillPercent}%';
  }

  String deckPaceLabel(int avgTimePerQuestionMs) {
    return t.learn.main.stats.decks.pacePerQuestion(
      pace: QuizMathStats.formatPaceSeconds(avgTimePerQuestionMs),
    );
  }

  String attemptDurationPaceLabel(AttemptHistoryCardModel model) {
    final duration = QuizMathStats.formatDurationCompact(model.timeMs);
    if (!model.hasQuestions) return duration;

    final pace = t.learn.main.stats.decks.pacePerQuestion(
      pace: QuizMathStats.formatPaceSeconds(model.avgPaceMs),
    );
    return '$duration ($pace)';
  }

  String formatAttemptTimestamp(DateTime date) {
    final history = t.learn.main.stats.deckDetail.history;
    return QuizMathStats.formatAttemptTimestamp(
      date,
      todayLabel: history.today,
      yesterdayLabel: history.yesterday,
      shortMonths: history.months,
    );
  }

  String formatTimeRange(
    BuildContext context,
    AttemptTimeRange range, {
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toLocal();
    final localizations = MaterialLocalizations.of(context);
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);

    final startDay = _formatDayLabel(range.start, referenceNow);
    final startTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(range.start),
      alwaysUse24HourFormat: use24Hour,
    );
    final endTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(range.end),
      alwaysUse24HourFormat: use24Hour,
    );

    if (range.isSameDay && startTime == endTime) {
      return '$startDay, $startTime';
    }
    if (range.isSameDay) {
      return '$startDay, $startTime → $endTime';
    }

    final endDay = _formatDayLabel(range.end, referenceNow);
    return '$startDay, $startTime → $endDay, $endTime';
  }

  String _formatDayLabel(DateTime date, DateTime now) {
    final history = t.learn.main.stats.deckDetail.history;
    final month = history.months[date.month - 1];
    return switch (DayRelation.resolve(date, now)) {
      DayRelation.today => history.today,
      DayRelation.yesterday => history.yesterday,
      DayRelation.thisYear => '$month ${date.day}',
      DayRelation.otherYear => '$month ${date.day}, ${date.year}',
    };
  }

  List<StatBadgeSpec> deckBadges(DeckSummaryCardModel model) {
    if (!model.canShowBadges) return const [];

    return [
      ?consistencyBadge(model.consistency),
      ?trendBadge(model.trend, model.trendDelta),
      bestDeckBadge(model.highestAccuracy),
    ];
  }

  List<StatBadgeSpec> attemptBadges(AttemptHistoryCardModel model) {
    return [
      if (model.showScoreDelta)
        scoreDeltaBadge(model.scoreComparison, model.scoreDelta),
      ?paceDeltaBadge(model.paceComparison, model.paceDeltaSeconds),
      ?bestAttemptBadge(model.bestBadge),
    ];
  }

  StatBadgeSpec? consistencyBadge(ScoreConsistency level) {
    final labels = t.learn.main.stats.consistency;
    return switch (level) {
      ScoreConsistency.verySteady => StatBadgeSpec(
        label: labels.verySteady,
        icon: Icons.verified_outlined,
        backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.correct,
      ),
      ScoreConsistency.fairlySteady => StatBadgeSpec(
        label: labels.fairlySteady,
        icon: Icons.tune_rounded,
        backgroundColor: colorScheme.surfaceContainerHighest,
        foregroundColor: colorScheme.onSurfaceVariant,
      ),
      ScoreConsistency.upAndDown => StatBadgeSpec(
        label: labels.upAndDown,
        icon: Icons.waves_rounded,
        backgroundColor: OutcomeColors.warning.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.warning,
      ),
      ScoreConsistency.notEnoughData => null,
    };
  }

  StatBadgeSpec? trendBadge(ScoreTrend? trend, int? delta) {
    if (trend == null || delta == null) return null;

    final deckStrings = t.learn.main.stats.decks;
    return switch (trend) {
      ScoreTrend.improving => StatBadgeSpec(
        label: deckStrings.trendImproving(delta: delta),
        icon: Icons.trending_up_rounded,
        backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.correct,
      ),
      ScoreTrend.declining => StatBadgeSpec(
        label: deckStrings.trendSlipping(delta: delta.abs()),
        icon: Icons.trending_down_rounded,
        backgroundColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
      ),
      ScoreTrend.steady => StatBadgeSpec(
        label: deckStrings.trendSteady,
        icon: Icons.trending_flat_rounded,
        backgroundColor: colorScheme.surfaceContainerHighest,
        foregroundColor: colorScheme.onSurfaceVariant,
      ),
    };
  }

  StatBadgeSpec bestDeckBadge(int highestAccuracy) {
    return StatBadgeSpec(
      label: t.learn.main.stats.decks.bestLabel(value: highestAccuracy),
      icon: Icons.emoji_events_rounded,
      backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
      foregroundColor: OutcomeColors.correct,
    );
  }

  StatBadgeSpec scoreDeltaBadge(ScoreDelta kind, int delta) {
    final history = t.learn.main.stats.deckDetail.history;
    return switch (kind) {
      ScoreDelta.above => StatBadgeSpec(
        label: history.deltaAbove(delta: delta),
        icon: Icons.trending_up_rounded,
        backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.correct,
      ),
      ScoreDelta.below => StatBadgeSpec(
        label: history.deltaBelow(delta: delta.abs()),
        icon: Icons.trending_down_rounded,
        backgroundColor: colorScheme.errorContainer,
        foregroundColor: colorScheme.onErrorContainer,
      ),
      ScoreDelta.same => StatBadgeSpec(
        label: history.deltaSame,
        icon: Icons.trending_flat_rounded,
        backgroundColor: colorScheme.surfaceContainerHighest,
        foregroundColor: colorScheme.onSurfaceVariant,
      ),
    };
  }

  StatBadgeSpec? paceDeltaBadge(PaceComparison? kind, int? deltaSeconds) {
    if (kind == null || deltaSeconds == null) return null;

    final history = t.learn.main.stats.deckDetail.history;
    return switch (kind) {
      PaceComparison.faster => StatBadgeSpec(
        label: history.paceFaster(delta: deltaSeconds.abs()),
        icon: Icons.bolt_rounded,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      PaceComparison.slower => StatBadgeSpec(
        label: history.paceSlower(delta: deltaSeconds),
        icon: Icons.hourglass_bottom_rounded,
        backgroundColor: colorScheme.surfaceContainerHighest,
        foregroundColor: colorScheme.onSurfaceVariant,
      ),
      PaceComparison.same => null,
    };
  }

  StatBadgeSpec? bestAttemptBadge(BestBadgeKind kind) {
    final history = t.learn.main.stats.deckDetail.history;
    return switch (kind) {
      BestBadgeKind.newBest => StatBadgeSpec(
        label: history.newBestBadge,
        icon: Icons.emoji_events_rounded,
        backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.correct,
      ),
      BestBadgeKind.best => StatBadgeSpec(
        label: history.bestBadge,
        icon: Icons.emoji_events_rounded,
        backgroundColor: OutcomeColors.correct.withValues(alpha: 0.14),
        foregroundColor: OutcomeColors.correct,
      ),
      BestBadgeKind.none => null,
    };
  }
}
