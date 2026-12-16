import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/inverse_question_card.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_option_tile.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class QuizQuestionScene extends StatelessWidget {
  const QuizQuestionScene({super.key});

  ButtonStyle _compactActionStyle(BuildContext context) {
    final theme = Theme.of(context);
    return ButtonStyle(
      visualDensity: VisualDensity.compact,
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionQuestion = context
        .select<QuizSessionController, QuizSessionQuestion?>(
          (c) => c.currentQuestion,
        );
    final currentIndex = context.select<QuizSessionController, int>(
      (c) => c.currentIndex,
    );
    final totalCount = context.select<QuizSessionController, int>(
      (c) => c.queueLength,
    );
    final isAnswered = context.select<QuizSessionController, bool>(
      (c) => c.isCurrentAnswered,
    );
    final selectedOptionId = context.select<QuizSessionController, String?>(
      (c) => c.selectedOptionId,
    );

    if (sessionQuestion == null) {
      return const SizedBox.shrink();
    }

    final controller = context.read<QuizSessionController>();
    final strings = t.learn.quizSession;
    final options = sessionQuestion.options;
    final actionStyle = _compactActionStyle(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InverseQuestionCard(
                        currentNumber: currentIndex + 1,
                        totalCount: totalCount,
                        prompt: sessionQuestion.prompt,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        clipBehavior: Clip.none,
                        padding: EdgeInsets.zero,
                        itemCount: options.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final option = options[index];

                          return QuizOptionTile(
                            index: index,
                            option: option,
                            isAnswered: isAnswered,
                            isChosen: option.id == selectedOptionId,
                            onTap: () =>
                                unawaited(controller.selectOption(option)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(0, AppSpacing.xs, 0, 0),
            child: Align(
              alignment: Alignment.centerRight,
              child: isAnswered
                  ? FilledButton.icon(
                      style: actionStyle,
                      onPressed: () => unawaited(controller.goToNextQuestion()),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 24),
                      label: Text(strings.nextAction),
                    )
                  : OutlinedButton.icon(
                      style: actionStyle,
                      onPressed: () =>
                          unawaited(controller.skipCurrentQuestion()),
                      icon: const Icon(Icons.skip_next_rounded, size: 24),
                      label: Text(strings.skipAction),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
