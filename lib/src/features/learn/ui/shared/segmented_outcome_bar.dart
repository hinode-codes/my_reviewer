import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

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
    this.correctColor = const Color(0xFF16A34A),
    this.skippedColor = const Color(0xFF6B7280),
    this.incorrectColor = const Color(0xFFDC2626),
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
    final total = correctCount + skippedCount + incorrectCount;

    final correctRatio = total == 0 ? 0.0 : correctCount / total;
    final correctPct = (correctRatio * 100).round();
    final skippedPct = total == 0 ? 0 : ((skippedCount / total) * 100).round();
    final wrongPct = total == 0 ? 0 : ((incorrectCount / total) * 100).round();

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
          LayoutBuilder(
            builder: (context, constraints) {
              const pillWidth = 48.0;
              final rawLeft =
                  constraints.maxWidth * correctRatio - pillWidth / 2;
              final clampedLeft = rawLeft.clamp(
                0.0,
                (constraints.maxWidth - pillWidth).clamp(0.0, double.infinity),
              );

              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 16,
                      child: Row(
                        children: [
                          if (correctCount > 0)
                            Expanded(
                              flex: correctCount,
                              child: Tooltip(
                                message: '$correctPct%',
                                triggerMode: TooltipTriggerMode.tap,
                                child: ColoredBox(
                                  color: correctColor,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          if (skippedCount > 0)
                            Expanded(
                              flex: skippedCount,
                              child: Tooltip(
                                message: '$skippedPct%',
                                triggerMode: TooltipTriggerMode.tap,
                                child: ColoredBox(
                                  color: skippedColor,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          if (incorrectCount > 0)
                            Expanded(
                              flex: incorrectCount,
                              child: Tooltip(
                                message: '$wrongPct%',
                                triggerMode: TooltipTriggerMode.tap,
                                child: ColoredBox(
                                  color: incorrectColor,
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: clampedLeft,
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
                          '$correctPct%',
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
