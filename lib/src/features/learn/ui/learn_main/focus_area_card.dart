import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/missed_questions_practice_sheet.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class FocusAreaCard extends StatelessWidget {
  const FocusAreaCard({super.key, this.onRetryMissed});

  final void Function(List<QuizQuestion> questions)? onRetryMissed;

  Future<void> _handleRetry(BuildContext context) async {
    final controller = context.read<LearnMainController>();
    final questions = await controller.loadMissedQuestions();
    if (!context.mounted || questions.isEmpty) return;

    if (onRetryMissed != null) {
      onRetryMissed!(questions);
      return;
    }

    await MissedQuestionsPracticeSheet.show(context, questions: questions);
  }

  @override
  Widget build(BuildContext context) {
    final showFocusArea = context.select<LearnMainController, bool>(
      (c) => c.showFocusArea,
    );
    final missedCount = context.select<LearnMainController, int>(
      (c) => c.missedQuestionCount,
    );
    final weakestCategory = context
        .select<LearnMainController, CategoryPerformance?>(
          (c) => c.weakestCategory,
        );

    if (!showFocusArea || missedCount == 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.focusArea;

    final weakestPercent =
        weakestCategory == null || weakestCategory.answered == 0
        ? null
        : ((weakestCategory.correct / weakestCategory.answered) * 100).round();

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.track_changes_rounded,
                    color: colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        weakestCategory != null && weakestPercent != null
                            ? strings.weakestCategorySummary(
                                category:
                                    weakestCategory.categoryName ??
                                    strings.uncategorized,
                                accuracy: weakestPercent,
                              )
                            : strings.missedCountSummary(count: missedCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: strings.dismissAction,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => unawaited(
                    context.read<LearnMainController>().dismissFocusArea(),
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: () => unawaited(_handleRetry(context)),
              icon: const Icon(Icons.replay_rounded),
              label: Text(strings.retryMissedAction(count: missedCount)),
            ),
          ],
        ),
      ),
    );
  }
}
