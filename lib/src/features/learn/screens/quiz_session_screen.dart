import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_question_scene.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_results_scene.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_resume_prompt_scene.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_retry_prompt_screen.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_session_header.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class QuizSessionScreen extends StatelessWidget {
  const QuizSessionScreen({super.key, required this.deckId});

  final String deckId;

  static const Duration _sceneTransitionDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final scene = context.select<QuizSessionController, QuizScene>(
      (c) => c.scene,
    );
    final deckTitle = context.select<QuizSessionController, String>(
      (c) => c.deckTitle,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: t.common.actions.close,
          icon: const Icon(Icons.close_rounded, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(deckTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (scene == QuizScene.question || scene == QuizScene.retryPrompt)
              const QuizSessionHeader(),
            Expanded(
              child: AnimatedSwitcher(
                duration: _sceneTransitionDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: switch (scene) {
                  QuizScene.loading => const Center(
                    key: ValueKey(QuizScene.loading),
                    child: CircularProgressIndicator.adaptive(),
                  ),
                  QuizScene.empty => _EmptyQuizDeckView(
                    key: const ValueKey(QuizScene.empty),
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  QuizScene.question => const QuizQuestionScene(
                    key: ValueKey(QuizScene.question),
                  ),
                  QuizScene.retryPrompt => QuizRetryPromptScene(
                    key: const ValueKey(QuizScene.retryPrompt),
                    onConfirmRetry: () =>
                        context.read<QuizSessionController>().startRetryRound(),
                    onSkipRetry: () => unawaited(
                      context
                          .read<QuizSessionController>()
                          .finishAndShowResults(),
                    ),
                  ),
                  QuizScene.resumePrompt => QuizResumePromptScene(
                    key: const ValueKey(QuizScene.resumePrompt),
                    onContinue: () => unawaited(
                      context
                          .read<QuizSessionController>()
                          .continueSavedSession(),
                    ),
                    onReset: () => unawaited(
                      context
                          .read<QuizSessionController>()
                          .resetAndStartFresh(),
                    ),
                  ),
                  QuizScene.results => QuizResultsScene(
                    key: const ValueKey(QuizScene.results),
                    onTryAgain: () => unawaited(
                      context.read<QuizSessionController>().restartQuiz(),
                    ),
                    onSeeStats: () {
                      // Intentionally left empty for now; will navigate to deck stats.
                    },
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyQuizDeckView extends StatelessWidget {
  const _EmptyQuizDeckView({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = t.learn.quizSession;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 24,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              strings.emptyDeck,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onBack, child: Text(strings.backToDeck)),
          ],
        ),
      ),
    );
  }
}
