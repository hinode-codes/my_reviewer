import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class QuizResultHeroBanner extends StatelessWidget {
  const QuizResultHeroBanner({
    super.key,
    required this.headline,
    required this.onTryAgain,
    required this.onSeeStats,
  });

  final String headline;
  final VoidCallback onTryAgain;
  final VoidCallback onSeeStats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.quizSession.results;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colorScheme.onInverseSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.onInverseSurface,
                      side: BorderSide(
                        color: colorScheme.onInverseSurface.withValues(
                          alpha: 0.4,
                        ),
                        width: 2,
                      ),
                    ),
                    onPressed: onSeeStats,
                    icon: const Icon(Icons.bar_chart_rounded, size: 20),
                    label: Text(strings.seeStats),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: onTryAgain,
                    icon: const Icon(Icons.replay_rounded, size: 20),
                    label: Text(strings.tryAgain),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
