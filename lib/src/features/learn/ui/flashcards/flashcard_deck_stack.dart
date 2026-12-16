import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/flashcards/flashcard_rating_bar.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class FlashcardDeckStack extends StatefulWidget {
  const FlashcardDeckStack({
    super.key,
    required this.remainingQuestions,
    required this.reviewSequence,
    required this.isFlipped,
    required this.isCurrentCardRetried,
    required this.intervalPreviews,
    required this.onFlip,
    required this.onRate,
  });

  final List<QuizQuestion> remainingQuestions;
  final int reviewSequence;
  final bool isFlipped;
  final bool isCurrentCardRetried;
  final Map<FlashcardRating, String> intervalPreviews;
  final VoidCallback onFlip;
  final Future<void> Function(FlashcardRating rating) onRate;

  @override
  State<FlashcardDeckStack> createState() => _FlashcardDeckStackState();
}

class _FlashcardDeckStackState extends State<FlashcardDeckStack>
    with TickerProviderStateMixin {
  late final AnimationController _flipController;
  late final AnimationController _discardController;
  late final Animation<double> _flipAnimation;
  late final Animation<Offset> _discardSlideAnimation;
  late final Animation<double> _discardFadeAnimation;

  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: widget.isFlipped ? 1.0 : 0.0,
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );

    _discardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _discardSlideAnimation =
        Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(1.25, -0.08),
        ).animate(
          CurvedAnimation(
            parent: _discardController,
            curve: Curves.easeInCubic,
          ),
        );
    _discardFadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _discardController, curve: Curves.easeIn),
    );
  }

  @override
  void didUpdateWidget(covariant FlashcardDeckStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldTopId = oldWidget.remainingQuestions.firstOrNull?.id;
    final newTopId = widget.remainingQuestions.firstOrNull?.id;

    if (oldWidget.reviewSequence != widget.reviewSequence ||
        oldTopId != newTopId ||
        oldWidget.remainingQuestions.length !=
            widget.remainingQuestions.length) {
      _isAnimatingOut = false;
      _discardController.reset();
      _flipController.value = widget.isFlipped ? 1.0 : 0.0;
    } else if (oldWidget.isFlipped != widget.isFlipped) {
      if (widget.isFlipped) {
        unawaited(_flipController.forward());
      } else {
        unawaited(_flipController.reverse());
      }
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    _discardController.dispose();
    super.dispose();
  }

  void _handleFrontTap() {
    if (_isAnimatingOut || _flipController.isAnimating || widget.isFlipped) {
      return;
    }
    widget.onFlip();
  }

  Future<void> _handleRate(FlashcardRating rating) async {
    if (_isAnimatingOut || !widget.isFlipped) return;
    setState(() {
      _isAnimatingOut = true;
    });

    try {
      await _discardController.forward();
      if (!mounted) return;
      await widget.onRate(rating);
    } finally {
      if (mounted && _isAnimatingOut) {
        setState(() {
          _isAnimatingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.remainingQuestions;
    if (questions.isEmpty) {
      return const SizedBox.shrink();
    }

    final topQuestion = questions.first;
    final visibleLayerCount = math.min(questions.length, 3);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final cardAspectRatio = isLandscape ? 4 / 3 : 1.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AspectRatio(
                aspectRatio: cardAspectRatio,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (visibleLayerCount >= 3)
                      const Positioned.fill(
                        child: _AngledEmptyCard(
                          angleRadians: -0.055,
                          offset: Offset(-8, 8),
                        ),
                      ),
                    if (visibleLayerCount >= 2)
                      const Positioned.fill(
                        child: _AngledEmptyCard(
                          angleRadians: 0.045,
                          offset: Offset(8, 4),
                        ),
                      ),
                    Positioned.fill(
                      child: FadeTransition(
                        opacity: _discardFadeAnimation,
                        child: SlideTransition(
                          position: _discardSlideAnimation,
                          child: AnimatedBuilder(
                            animation: _flipAnimation,
                            builder: (context, _) {
                              final value = _flipAnimation.value;
                              final isBackVisible = value >= 0.5;
                              final rotationY = value * math.pi;

                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateY(rotationY),
                                child: isBackVisible
                                    ? Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..rotateY(math.pi),
                                        child: _FlashcardBackFace(
                                          question: topQuestion,
                                        ),
                                      )
                                    : _FlashcardFrontFace(
                                        question: topQuestion,
                                        onTap: _handleFrontTap,
                                      ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        FlashcardRatingBar(
          isEnabled: widget.isFlipped && !_isAnimatingOut,
          intervalPreviews: widget.intervalPreviews,
          onRate: (rating) => unawaited(_handleRate(rating)),
          isCurrentCardRetried: widget.isCurrentCardRetried,
        ),
      ],
    );
  }
}

class _AngledEmptyCard extends StatelessWidget {
  const _AngledEmptyCard({required this.angleRadians, required this.offset});

  final double angleRadians;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angleRadians,
        child: const Card.outlined(
          margin: EdgeInsets.zero,
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _FlashcardFrontFace extends StatelessWidget {
  const _FlashcardFrontFace({required this.question, required this.onTap});

  final QuizQuestion question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.flashcards;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      question.prompt,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.touch_app_outlined, size: 16),
                  const SizedBox(width: 8),
                  Text(copy.tapToFlip, style: theme.textTheme.labelMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlashcardBackFace extends StatelessWidget {
  const _FlashcardBackFace({required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              question.prompt,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge,
            ),
            const Divider(height: 24),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    question.correctOption.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
