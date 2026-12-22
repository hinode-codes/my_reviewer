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
  const QuizSessionScreen({
    super.key,
    required this.deckId,
    required this.onSeeStats,
  });

  final String deckId;
  final ValueChanged<String> onSeeStats;
  static const Duration _sceneTransitionDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final scene = context.select<QuizSessionController, QuizScene>(
      (c) => c.scene,
    );
    final deckTitle = context.select<QuizSessionController, String>(
      (c) => c.deckTitle,
    );
    final showHeader =
        scene == QuizScene.question || scene == QuizScene.retryPrompt;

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
            AnimatedSize(
              duration: _sceneTransitionDuration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              clipBehavior: Clip.hardEdge,
              child: showHeader
                  ? const QuizSessionHeader()
                  : const SizedBox(width: double.infinity),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: _sceneTransitionDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.topCenter,
                    children: [...previousChildren, ?currentChild],
                  );
                },
                child: switch (scene) {
                  QuizScene.loading => const Center(
                    key: ValueKey(QuizScene.loading),
                    child: CircularProgressIndicator.adaptive(),
                  ),
                  QuizScene.empty => _EmptyQuizDeckView(
                    key: const ValueKey(QuizScene.empty),
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  QuizScene.question => const _QuestionSlideSwitcher(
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
                      final attemptId = context
                          .read<QuizSessionController>()
                          .completedAttemptId;
                      if (attemptId != null) onSeeStats(attemptId);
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

class _QuestionSlideSwitcher extends StatelessWidget {
  const _QuestionSlideSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final snapshot = context
        .select<QuizSessionController, QuizQuestionSceneSnapshot?>(
          QuizQuestionSceneSnapshot.maybeFromController,
        );
    return _QuestionSlideStage(snapshot: snapshot);
  }
}

class _QuestionSlideStage extends StatefulWidget {
  const _QuestionSlideStage({required this.snapshot});

  final QuizQuestionSceneSnapshot? snapshot;

  @override
  State<_QuestionSlideStage> createState() => _QuestionSlideStageState();
}

class _QuestionSlideStageState extends State<_QuestionSlideStage>
    with SingleTickerProviderStateMixin {
  static const Duration _slideDuration = Duration(milliseconds: 250);

  late final AnimationController _controller;
  late final CurvedAnimation _curve;

  QuizQuestionSceneSnapshot? _current;
  QuizQuestionSceneSnapshot? _outgoing;
  double _outgoingStartDx = 0.0;
  double _incomingStartDx = 0.0;

  @override
  void initState() {
    super.initState();
    _current = widget.snapshot;
    _controller = AnimationController(
      vsync: this,
      duration: _slideDuration,
      value: 1.0,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _outgoing != null && mounted) {
        setState(() {
          _outgoing = null;
          _incomingStartDx = 0.0;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant _QuestionSlideStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.snapshot;

    // Ignore null updates while the outer switcher fades this scene out.
    if (next == null) return;

    final current = _current;
    if (current == null) {
      _current = next;
      _outgoing = null;
      _incomingStartDx = 0.0;
      _controller.value = 1.0;
      return;
    }

    // Same question (for example, answer state changed): update in place.
    if (current.slotKey == next.slotKey) {
      _current = next;
      return;
    }

    // Capture the active card's exact offset so rapid taps never teleport.
    final currentDx = _incomingStartDx * (1.0 - _curve.value);
    _outgoing = current;
    _outgoingStartDx = currentDx;
    _current = next;
    _incomingStartDx = 1.0;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    if (current == null) {
      return const SizedBox.shrink();
    }

    final outgoing = _outgoing;

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (outgoing != null)
            Positioned.fill(
              key: ValueKey(outgoing.slotKey),
              child: _SlideItem(
                animation: _curve,
                beginDx: _outgoingStartDx,
                endDx: -1.0,
                isExiting: true,
                child: RepaintBoundary(
                  child: QuizQuestionScene(snapshot: outgoing),
                ),
              ),
            ),
          Positioned.fill(
            key: ValueKey(current.slotKey),
            child: _SlideItem(
              animation: _curve,
              beginDx: outgoing == null ? 0.0 : _incomingStartDx,
              endDx: 0.0,
              isExiting: false,
              child: RepaintBoundary(
                child: QuizQuestionScene(snapshot: current),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideItem extends StatelessWidget {
  const _SlideItem({
    required this.animation,
    required this.beginDx,
    required this.endDx,
    required this.isExiting,
    required this.child,
  });

  final Animation<double> animation;
  final double beginDx;
  final double endDx;
  final bool isExiting;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: isExiting,
      child: ExcludeFocus(
        excluding: isExiting,
        child: AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final dx = beginDx + (endDx - beginDx) * animation.value;
            return FractionalTranslation(
              translation: Offset(dx, 0.0),
              child: child,
            );
          },
        ),
      ),
    );
  }
}
