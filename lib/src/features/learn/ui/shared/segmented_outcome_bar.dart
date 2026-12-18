import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/stats_card_models.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class OutcomeColors {
  const OutcomeColors._();

  static const Color correct = Color(0xFF16A34A);
  static const Color skipped = Color(0xFF6B7280);
  static const Color incorrect = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
}

class SegmentedOutcomeTrack extends StatelessWidget {
  const SegmentedOutcomeTrack({
    super.key,
    required this.breakdown,
    this.barHeight = 16,
    this.pillWidth = 48,
    this.correctColor = OutcomeColors.correct,
    this.skippedColor = OutcomeColors.skipped,
    this.incorrectColor = OutcomeColors.incorrect,
    this.semanticsLabel,
  });

  static const double _minPillHeight = 24;

  final OutcomeBreakdown breakdown;
  final double barHeight;
  final double pillWidth;
  final Color correctColor;
  final Color skippedColor;
  final Color incorrectColor;
  final String? semanticsLabel;

  Color _colorFor(OutcomeKind kind) {
    return switch (kind) {
      OutcomeKind.correct => correctColor,
      OutcomeKind.skipped => skippedColor,
      OutcomeKind.incorrect => incorrectColor,
    };
  }

  Widget _buildFill(ColorScheme colorScheme) {
    if (breakdown.isEmpty) {
      return ColoredBox(color: colorScheme.surfaceContainerHighest);
    }

    return Row(
      children: [
        for (final segment in breakdown.nonEmptySegments)
          Expanded(
            flex: segment.count,
            child: Tooltip(
              message: '${segment.percent}%',
              triggerMode: TooltipTriggerMode.tap,
              child: ColoredBox(
                color: _colorFor(segment.kind),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final track = SizedBox(
      height: math.max(barHeight, _minPillHeight),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pillLeft = breakdown.pillLeftOffset(
            trackWidth: constraints.maxWidth,
            pillWidth: pillWidth,
          );

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(barHeight / 2),
                child: SizedBox(
                  height: barHeight,
                  width: double.infinity,
                  child: _buildFill(colorScheme),
                ),
              ),
              Positioned(
                left: pillLeft,
                child: IgnorePointer(
                  child: Container(
                    width: pillWidth,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${breakdown.pillPercent}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF0F172A),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    if (semanticsLabel case final label?) {
      return Semantics(label: label, excludeSemantics: true, child: track);
    }
    return track;
  }
}

class SegmentedOutcomeBar extends StatelessWidget {
  const SegmentedOutcomeBar({
    super.key,
    required this.title,
    required this.correctCount,
    required this.skippedCount,
    required this.incorrectCount,
    required this.correctLabel,
    required this.skippedLabel,
    required this.incorrectLabel,
    this.correctColor = OutcomeColors.correct,
    this.skippedColor = OutcomeColors.skipped,
    this.incorrectColor = OutcomeColors.incorrect,
  });

  final String title;
  final int correctCount;
  final int skippedCount;
  final int incorrectCount;
  final String correctLabel;
  final String skippedLabel;
  final String incorrectLabel;
  final Color correctColor;
  final Color skippedColor;
  final Color incorrectColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final breakdown = OutcomeBreakdown(
      correct: correctCount,
      skipped: skippedCount,
      incorrect: incorrectCount,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedOutcomeTrack(
            breakdown: breakdown,
            correctColor: correctColor,
            skippedColor: skippedColor,
            incorrectColor: incorrectColor,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: AppSpacing.sm,
            children: [
              _OutcomeLegendDot(
                color: correctColor,
                label: '$correctLabel ($correctCount)',
              ),
              _OutcomeLegendDot(
                color: skippedColor,
                label: '$skippedLabel ($skippedCount)',
              ),
              _OutcomeLegendDot(
                color: incorrectColor,
                label: '$incorrectLabel ($incorrectCount)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OutcomeLegendDot extends StatelessWidget {
  const _OutcomeLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
