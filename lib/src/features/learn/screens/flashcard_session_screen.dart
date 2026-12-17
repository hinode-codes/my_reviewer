import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/flashcard_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/services/anki_sm2_scheduler.dart';
import 'package:my_reviewer/src/features/learn/ui/flashcards/flashcard_deck_stack.dart';
import 'package:my_reviewer/src/features/learn/ui/flashcards/flashcard_empty_complete_view.dart';
import 'package:my_reviewer/src/features/learn/ui/flashcards/flashcard_progress_header.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/attempt_resume_prompt.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class FlashcardSessionScreen extends StatefulWidget {
  const FlashcardSessionScreen({super.key, required this.deckId});

  final String deckId;

  @override
  State<FlashcardSessionScreen> createState() => _FlashcardSessionScreenState();
}

class _FlashcardSessionScreenState extends State<FlashcardSessionScreen> {
  bool _isPromptingResume = false;

  Future<void> _promptResumeIfNeeded(AttemptSession session) async {
    if (_isPromptingResume || !mounted) return;
    _isPromptingResume = true;

    try {
      final controller = context.read<FlashcardSessionController>();
      final decision = await AttemptResumePrompt.show(
        context,
        mode: AttemptMode.flashcards,
        answeredCount: session.answeredQuestionIds.length,
        totalCount: controller.totalSessionQuestions,
      );

      if (!mounted) return;

      switch (decision) {
        case AttemptResumeDecision.continueAttempt:
          await controller.resumeExistingSession();
        case AttemptResumeDecision.restartAttempt:
          await controller.restartExistingSession();
      }
    } finally {
      _isPromptingResume = false;
    }
  }

  String _formatNextDueLabel(DateTime? nextDueAt) {
    if (nextDueAt == null) return '';
    final diffMinutes = nextDueAt.difference(DateTime.now()).inMinutes;
    return AnkiSm2Scheduler.formatInterval(diffMinutes.clamp(1, 5256000));
  }

  @override
  Widget build(BuildContext context) {
    final deckTitle = context.select<FlashcardSessionController, String>(
      (c) => c.deck?.name ?? t.learn.flashcards.defaultTitle,
    );
    final isLoading = context.select<FlashcardSessionController, bool>(
      (c) => c.isLoading,
    );
    final canRestart = context.select<FlashcardSessionController, bool>(
      (c) => c.canRestart,
    );
    final pendingSession = context
        .select<FlashcardSessionController, AttemptSession?>(
          (c) => c.pendingResumeSession,
        );
    final isComplete = context.select<FlashcardSessionController, bool>(
      (c) => c.isComplete,
    );
    final isAllCaughtUp = context.select<FlashcardSessionController, bool>(
      (c) => c.isAllCaughtUp,
    );
    final nextDueAt = context.select<FlashcardSessionController, DateTime?>(
      (c) => c.nextDueAt,
    );
    final cardsLeft = context.select<FlashcardSessionController, int>(
      (c) => c.cardsLeft,
    );
    final progress = context.select<FlashcardSessionController, double>(
      (c) => c.progress,
    );
    final remainingQuestions = context
        .select<FlashcardSessionController, List<QuizQuestion>>(
          (c) => c.remainingQuestions,
        );
    final isFlipped = context.select<FlashcardSessionController, bool>(
      (c) => c.isFlipped,
    );
    final intervalPreviews = context
        .select<FlashcardSessionController, Map<FlashcardRating, String>>(
          (c) => c.currentIntervalPreviews,
        );
    final reviewSequence = context.select<FlashcardSessionController, int>(
      (c) => c.reviewSequence,
    );
    final isCurrentCardRetried = context
        .select<FlashcardSessionController, bool>(
          (c) => c.isCurrentCardRetried,
        );
    if (pendingSession != null && !_isPromptingResume) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_promptResumeIfNeeded(pendingSession));
      });
    }

    final controller = context.read<FlashcardSessionController>();
    final copy = t.learn.flashcards;

    return Scaffold(
      appBar: AppBar(
        title: Text(deckTitle),
        actions: [
          if (!isComplete && !isAllCaughtUp)
            IconButton(
              tooltip: t.learn.attemptResumeDialog.restartAction,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: canRestart
                  ? () => unawaited(controller.restart())
                  : null,
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.all),
          child: isLoading || pendingSession != null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FlashcardProgressHeader(
                      cardsLeft: cardsLeft,
                      progress: progress,
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: isAllCaughtUp
                          ? FlashcardEmptyCompleteView(
                              message: copy.caughtUp.message(
                                nextDue: _formatNextDueLabel(nextDueAt),
                              ),
                              secondaryLabel: copy.caughtUp.studyAhead,
                              onTryQuiz: () =>
                                  LearnDeckQuizRouteData(deckId: widget.deckId)
                                      .push(context),
                              onSecondaryAction: () =>
                                  unawaited(controller.studyAhead()),
                            )
                          : isComplete
                          ? FlashcardEmptyCompleteView(
                              message: copy.complete.message,
                              secondaryLabel: copy.complete.tryAgain,
                              onTryQuiz: () =>
                                  LearnDeckQuizRouteData(deckId: widget.deckId)
                                      .go(context),
                              onSecondaryAction: () =>
                                  unawaited(controller.restart()),
                            )
                          : FlashcardDeckStack(
                              remainingQuestions: remainingQuestions,
                              reviewSequence: reviewSequence,
                              isFlipped: isFlipped,
                              intervalPreviews: intervalPreviews,
                              onFlip: controller.flipCurrentCard,
                              onRate: controller.rateCurrentCard,
                              isCurrentCardRetried: isCurrentCardRetried,
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
