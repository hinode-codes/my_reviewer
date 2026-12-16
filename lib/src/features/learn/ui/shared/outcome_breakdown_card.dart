import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class OutcomeBreakdownCard extends StatelessWidget {
  const OutcomeBreakdownCard({
    super.key,
    required this.title,
    required this.buckets,
    required this.correctLabel,
    required this.skippedLabel,
    required this.incorrectLabel,
    this.correctColor = const Color(0xFF16A34A),
    this.skippedColor = const Color(0xFF6B7280),
    this.incorrectColor = const Color(0xFFDC2626),
  });

  final String title;
  final List<QuizBreakdownBucket> buckets;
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
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < buckets.length; i++) ...[
            if (i > 0) const Divider(height: 24),
            Text(
              buckets[i].label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _BreakdownOutcomeRow(
              color: correctColor,
              label: correctLabel,
              count: buckets[i].correct,
            ),
            const SizedBox(height: AppSpacing.xs),
            _BreakdownOutcomeRow(
              color: incorrectColor,
              label: incorrectLabel,
              count: buckets[i].incorrect,
            ),
            const SizedBox(height: AppSpacing.xs),
            _BreakdownOutcomeRow(
              color: skippedColor,
              label: skippedLabel,
              count: buckets[i].skipped,
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakdownOutcomeRow extends StatelessWidget {
  const _BreakdownOutcomeRow({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$count',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
