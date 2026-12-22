import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/flashcards/flashcard_rating_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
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
  /// Pivot below the card center so trailing cards fan gently in an arc.
  /// `Alignment(0, 2.0)` sits at `(0.5 * W, 1.5 * H)` in card coordinates
  /// (`0.5 * H` below the bottom edge).
  static const Alignment _fanPivot = Alignment(0.0, 2.0);

  /// Shows the straight front card (index 0) plus up to 4 silhouettes (1..4).
  /// Cards at index 5+ stay at opacity 0 and fade in as the stack advances.
  static const int _maxVisibleCards = 5;
  static const double _stepAngle = 0.020; // ~1.15° per card behind the front
  static const double _maxVisibleAngle = _stepAngle * (_maxVisibleCards - 1);
  static const List<double> _slotOpacities = [
    1.0, // 0: active front card
    1.0, // 1
    0.80, // 2
    0.55, // 3
    0.28, // 4: 5th card fades softly out
    0.0, // 5+: hidden
  ];

  late final AnimationController _flipController;
  late final AnimationController _discardController;
  late final AnimationController _insertController;
  late final Animation<double> _flipAnimation;
  late final Listenable _deckMotionListenable;

  bool _isAnimatingOut = false;
  bool _isRequeueTransition = false;
  int _requeueTargetIndex = 0;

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
      duration: const Duration(milliseconds: 280),
    );
    _insertController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _deckMotionListenable = Listenable.merge([
      _discardController,
      _insertController,
    ]);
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
      _isRequeueTransition = false;
      _requeueTargetIndex = 0;
      _discardController
        ..stop()
        ..reset();
      _insertController
        ..stop()
        ..reset();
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
    _insertController.dispose();
    super.dispose();
  }

  /// Front card (index 0) is always straight (`0.0`); cards behind it fan
  /// subtly to the left (negative angle).
  static double _angleFor(double index) =>
      index <= 0.0 ? 0.0 : -_stepAngle * index;

  static double _opacityFor(double index) {
    if (index <= 0.0) return _slotOpacities.first;
    if (index >= _slotOpacities.length - 1) return _slotOpacities.last;
    final lo = index.floor();
    final hi = lo + 1;
    return _lerpDouble(_slotOpacities[lo], _slotOpacities[hi], index - lo);
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;

  void _handleFrontTap() {
    if (_isAnimatingOut || _flipController.isAnimating || widget.isFlipped) {
      return;
    }
    widget.onFlip();
  }

  Future<void> _handleRate(FlashcardRating rating) async {
    if (_isAnimatingOut || !widget.isFlipped) return;

    final isNowRequeue =
        rating == FlashcardRating.again && !widget.isCurrentCardRetried;
    final startSequence = widget.reviewSequence;
    final count = widget.remainingQuestions.length;

    setState(() {
      _isAnimatingOut = true;
      _isRequeueTransition = isNowRequeue;
      _requeueTargetIndex = isNowRequeue ? math.min(3, count - 1) : 0;
      _discardController.reset();
      _insertController.reset();
    });

    try {
      await _discardController.forward();
      if (!mounted || widget.reviewSequence != startSequence) return;

      if (isNowRequeue) {
        await _insertController.forward();
        if (!mounted || widget.reviewSequence != startSequence) return;
      }

      await widget.onRate(rating);
    } finally {
      if (mounted &&
          _isAnimatingOut &&
          widget.reviewSequence == startSequence) {
        setState(() {
          _isAnimatingOut = false;
          _isRequeueTransition = false;
          _requeueTargetIndex = 0;
          _discardController.reset();
          _insertController.reset();
        });
      }
    }
  }

  BorderRadius _resolveCardRadius(BuildContext context) {
    final shape = Theme.of(context).cardTheme.shape;
    if (shape is RoundedRectangleBorder) {
      return shape.borderRadius.resolve(Directionality.of(context));
    }
    return BorderRadius.circular(12);
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.remainingQuestions;
    if (questions.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final count = questions.length;
    final topQuestion = questions.first;
    final nextQuestion = count >= 2 ? questions[1] : null;
    final cardRadius = _resolveCardRadius(context);
    final silhouetteFrontColor =
        theme.cardTheme.color ?? colorScheme.surfaceContainerLow;
    final silhouetteBackColor = colorScheme.surfaceContainerHigh;
    final silhouetteBorderColor = colorScheme.outlineVariant;
    final scaffoldBackground = theme.scaffoldBackgroundColor;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final cardAspectRatio = isLandscape ? 4 / 3 : 1.0;

    // Hoisted outside AnimatedBuilder so the 3D flip never rebuilds card text.
    final frontFace = _FlashcardFrontFace(
      question: topQuestion,
      onTap: _handleFrontTap,
    );
    final backFace = Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(math.pi),
      child: _FlashcardBackFace(question: topQuestion),
    );
    final nextFrontFace = nextQuestion == null
        ? null
        : IgnorePointer(
            child: _FlashcardFrontFace(question: nextQuestion, onTap: () {}),
          );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Reserve exact space for up to 4 cards fanning left behind
                  // the straight front card so nothing clips and card size
                  // never jumps as the deck shrinks.
                  final sinT = math.sin(_maxVisibleAngle);
                  final oneMinusCos = 1.0 - math.cos(_maxVisibleAngle);
                  final leftFactor = math.max(
                    0.0,
                    1.5 * sinT - 0.5 * cardAspectRatio * oneMinusCos,
                  );
                  final topFactor = math.max(
                    0.0,
                    0.5 * cardAspectRatio * sinT - 1.5 * oneMinusCos,
                  );
                  final bottomFactor = math.max(
                    0.0,
                    0.5 * cardAspectRatio * sinT + 0.5 * oneMinusCos,
                  );

                  final widthFactor = cardAspectRatio + leftFactor;
                  final heightFactor = 1.0 + topFactor + bottomFactor;

                  final availW = constraints.maxWidth;
                  final availH = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : availW / cardAspectRatio;
                  final cardH = math.max(
                    120.0,
                    math.min(availW / widthFactor, availH / heightFactor),
                  );
                  final cardW = cardH * cardAspectRatio;
                  final leftOverhang = cardH * leftFactor;
                  final topOverhang = cardH * topFactor;
                  final bottomOverhang = cardH * bottomFactor;

                  return Center(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: leftOverhang,
                        top: topOverhang,
                        bottom: bottomOverhang,
                      ),
                      child: SizedBox(
                        width: cardW,
                        height: cardH,
                        child: AnimatedBuilder(
                          animation: _deckMotionListenable,
                          builder: (context, _) {
                            final discardT = _discardController.value;
                            final insertT = _insertController.value;
                            final shiftT = Curves.easeOutCubic.transform(
                              discardT,
                            );

                            // Straight front card exits cleanly rightward with
                            // a slight lift and gentle follow-through tilt.
                            final exitEase = Curves.easeInCubic.transform(
                              discardT,
                            );
                            final exitDist = cardW * 1.35 * exitEase;
                            final exitOffset = Offset(
                              exitDist,
                              -cardH * 0.06 * exitEase,
                            );
                            final exitExtraAngle = exitEase * 0.08;
                            final exitFadeT = ((discardT - 0.35) / 0.65).clamp(
                              0.0,
                              1.0,
                            );
                            final exitOpacity =
                                1.0 - Curves.easeIn.transform(exitFadeT);

                            // Next card un-tilts from slot 1 into upright slot 0.
                            final nextAngle = nextQuestion == null
                                ? 0.0
                                : _lerpDouble(_angleFor(1.0), 0.0, shiftT);

                            final isSingleRequeueReturning =
                                _isAnimatingOut &&
                                _isRequeueTransition &&
                                count == 1 &&
                                insertT > 0.0;

                            return Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: [
                                if (count >= 2)
                                  Positioned.fill(
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        painter: _PokerDeckSilhouettesPainter(
                                          count: count,
                                          maxVisibleCards: _maxVisibleCards,
                                          isAnimatingOut: _isAnimatingOut,
                                          isRequeueTransition:
                                              _isRequeueTransition,
                                          requeueTargetIndex:
                                              _requeueTargetIndex,
                                          shiftProgress: shiftT,
                                          insertProgress: insertT,
                                          borderRadius: cardRadius,
                                          frontFill: silhouetteFrontColor,
                                          backFill: silhouetteBackColor,
                                          scaffoldBackground:
                                              scaffoldBackground,
                                          borderColor: silhouetteBorderColor,
                                          incomingHighlightColor:
                                              colorScheme.primary,
                                          stepAngle: _stepAngle,
                                          angleFor: _angleFor,
                                          opacityFor: _opacityFor,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (_isAnimatingOut && nextFrontFace != null)
                                  Positioned.fill(
                                    child: Transform.rotate(
                                      angle: nextAngle,
                                      alignment: _fanPivot,
                                      child: nextFrontFace,
                                    ),
                                  ),
                                if (isSingleRequeueReturning)
                                  Positioned.fill(
                                    child: _buildReturningSingleCard(
                                      cardH: cardH,
                                      insertT: insertT,
                                      child: frontFace,
                                    ),
                                  )
                                else if (!_isAnimatingOut || exitOpacity > 0.0)
                                  Positioned.fill(
                                    child: Opacity(
                                      opacity: _isAnimatingOut
                                          ? exitOpacity
                                          : 1.0,
                                      child: Transform.translate(
                                        offset: _isAnimatingOut
                                            ? exitOffset
                                            : Offset.zero,
                                        child: Transform.rotate(
                                          angle: _isAnimatingOut
                                              ? exitExtraAngle
                                              : 0.0,
                                          alignment: _fanPivot,
                                          child: AnimatedBuilder(
                                            animation: _flipAnimation,
                                            builder: (context, _) {
                                              final value =
                                                  _flipAnimation.value;
                                              final isBackVisible =
                                                  value >= 0.5;
                                              final rotationY = value * math.pi;

                                              return Transform(
                                                alignment: Alignment.center,
                                                transform: Matrix4.identity()
                                                  ..setEntry(3, 2, 0.001)
                                                  ..rotateY(rotationY),
                                                child: isBackVisible
                                                    ? backFace
                                                    : frontFace,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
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

  Widget _buildReturningSingleCard({
    required double cardH,
    required double insertT,
    required Widget child,
  }) {
    final easedPos = Curves.easeOutBack.transform(insertT);
    final clampedPos = insertT.clamp(0.0, 1.0);
    final opacity = Curves.easeOut.transform(
      (clampedPos / 0.45).clamp(0.0, 1.0),
    );
    final offsetY = (1.0 - easedPos) * cardH * 0.60;
    final angle = _lerpDouble(-_stepAngle, 0.0, easedPos);

    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle,
        alignment: _fanPivot,
        child: Transform.translate(offset: Offset(0, offsetY), child: child),
      ),
    );
  }
}

class _PokerDeckSilhouettesPainter extends CustomPainter {
  const _PokerDeckSilhouettesPainter({
    required this.count,
    required this.maxVisibleCards,
    required this.isAnimatingOut,
    required this.isRequeueTransition,
    required this.requeueTargetIndex,
    required this.shiftProgress,
    required this.insertProgress,
    required this.borderRadius,
    required this.frontFill,
    required this.backFill,
    required this.scaffoldBackground,
    required this.borderColor,
    required this.incomingHighlightColor,
    required this.stepAngle,
    required this.angleFor,
    required this.opacityFor,
  });

  final int count;
  final int maxVisibleCards;
  final bool isAnimatingOut;
  final bool isRequeueTransition;
  final int requeueTargetIndex;
  final double shiftProgress;
  final double insertProgress;
  final BorderRadius borderRadius;
  final Color frontFill;
  final Color backFill;
  final Color scaffoldBackground;
  final Color borderColor;
  final Color incomingHighlightColor;
  final double stepAngle;
  final double Function(double index) angleFor;
  final double Function(double index) opacityFor;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final pivotX = size.width * 0.5;
    final pivotY = size.height * 1.5;
    final maxDepthDenom = math.max(1, maxVisibleCards - 1);

    void drawSilhouette({
      required double effectiveIndex,
      double? overrideAngle,
      double? overrideOpacity,
      double offsetY = 0.0,
      Color? overrideBorderColor,
      double solidMix = 1.0,
    }) {
      final opacity = (overrideOpacity ?? opacityFor(effectiveIndex)).clamp(
        0.0,
        1.0,
      );
      if (opacity <= 0.001) return;

      final depthFraction = (effectiveIndex / maxDepthDenom).clamp(0.0, 1.0);
      final angle = overrideAngle ?? angleFor(effectiveIndex);
      final fillBase = Color.lerp(frontFill, backFill, depthFraction * 0.45)!;
      final translucentFill = fillBase.withValues(alpha: fillBase.a * opacity);
      final opaqueFadedFill = Color.alphaBlend(
        translucentFill,
        scaffoldBackground,
      );
      final resolvedFill = solidMix >= 1.0
          ? opaqueFadedFill
          : solidMix <= 0.0
          ? translucentFill
          : Color.lerp(translucentFill, opaqueFadedFill, solidMix)!;

      final effectiveBorder = overrideBorderColor ?? borderColor;
      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = resolvedFill;
      final strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = effectiveBorder.withValues(
          alpha: effectiveBorder.a * opacity,
        );

      canvas.save();
      canvas.translate(pivotX, pivotY);
      canvas.rotate(angle);
      canvas.translate(-pivotX, -pivotY);
      if (offsetY != 0.0) {
        canvas.translate(0.0, offsetY);
      }
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, strokePaint);
      canvas.restore();
    }

    if (!isAnimatingOut) {
      // Idle: paint only the visible silhouettes (indices 1..4) back-to-front.
      final maxIdx = math.min(count - 1, maxVisibleCards - 1);
      for (var i = maxIdx; i >= 1; i--) {
        drawSilhouette(effectiveIndex: i.toDouble());
      }
      return;
    }

    if (!isRequeueTransition) {
      // Normal discard: indices 2..5 glide forward into 1..4 so any hidden
      // 6th card smoothly fades in at the back edge as the deck advances.
      final maxIdx = math.min(count - 1, maxVisibleCards);
      for (var i = maxIdx; i >= 2; i--) {
        final effectiveIdx = _lerp(
          i.toDouble(),
          (i - 1).toDouble(),
          shiftProgress,
        );
        drawSilhouette(effectiveIndex: effectiveIdx);
      }
      return;
    }

    // "Now" requeue: draw in final stack order so the card rising from the
    // bottom tucks naturally between cards behind and in front of it.
    final maxFinalIdx = math.min(count - 1, maxVisibleCards - 1);
    for (var finalIdx = maxFinalIdx; finalIdx >= 1; finalIdx--) {
      if (finalIdx == requeueTargetIndex) {
        if (insertProgress <= 0.0) continue;
        final clamped = insertProgress.clamp(0.0, 1.0);
        final easedPos = Curves.easeOutBack.transform(clamped);
        final targetIdx = finalIdx.toDouble();
        final targetOpacity = opacityFor(targetIdx);
        final opacity =
            targetOpacity *
            Curves.easeOut.transform((clamped / 0.45).clamp(0.0, 1.0));
        final baseAngle = angleFor(targetIdx);
        final angle = _lerp(baseAngle - stepAngle * 0.7, baseAngle, easedPos);
        final offsetY = (1.0 - easedPos) * size.height * 0.60;
        final highlightBorder = Color.lerp(
          incomingHighlightColor,
          borderColor,
          clamped,
        )!;
        // Rise translucently over the lower stack, then blend solid into the
        // scaffold background as it settles so it matches idle frames cleanly.
        final solidMix = ((clamped - 0.55) / 0.45).clamp(0.0, 1.0);

        drawSilhouette(
          effectiveIndex: targetIdx,
          overrideAngle: angle,
          overrideOpacity: opacity,
          offsetY: offsetY,
          overrideBorderColor: highlightBorder,
          solidMix: solidMix,
        );
      } else {
        final oldIdx = finalIdx < requeueTargetIndex ? finalIdx + 1 : finalIdx;
        final effectiveIdx = _lerp(
          oldIdx.toDouble(),
          finalIdx.toDouble(),
          shiftProgress,
        );
        drawSilhouette(effectiveIndex: effectiveIdx);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PokerDeckSilhouettesPainter oldDelegate) {
    return oldDelegate.count != count ||
        oldDelegate.maxVisibleCards != maxVisibleCards ||
        oldDelegate.isAnimatingOut != isAnimatingOut ||
        oldDelegate.isRequeueTransition != isRequeueTransition ||
        oldDelegate.requeueTargetIndex != requeueTargetIndex ||
        oldDelegate.shiftProgress != shiftProgress ||
        oldDelegate.insertProgress != insertProgress ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.frontFill != frontFill ||
        oldDelegate.backFill != backFill ||
        oldDelegate.scaffoldBackground != scaffoldBackground ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.incomingHighlightColor != incomingHighlightColor ||
        oldDelegate.stepAngle != stepAngle;
  }
}

final RegExp _tableSeparatorLine = RegExp(
  r'^\s*\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)+\|?\s*$|^\s*\|\s*:?-{1,}:?\s*\|\s*$',
  multiLine: true,
);

class _FlashcardFrontFace extends StatelessWidget {
  const _FlashcardFrontFace({required this.question, required this.onTap});

  final QuizQuestion question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.flashcards;
    final hasTable = _tableSeparatorLine.hasMatch(question.prompt);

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
                    child: QuizPromptText(
                      question.prompt,
                      textAlign: TextAlign.center,
                      style:
                          (hasTable
                                  ? theme.textTheme.bodyMedium
                                  : theme.textTheme.titleLarge)
                              ?.copyWith(fontWeight: FontWeight.w600),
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
    final colorScheme = theme.colorScheme;
    final hasTable = _tableSeparatorLine.hasMatch(question.prompt);

    final List<String>? filledBlanks;
    final Widget answerContent;

    if (question.kind == QuestionKind.fillInTheBlank) {
      final orderedBlanks = [
        for (final option in question.options)
          if (option.role == OptionRole.correct) option,
      ]..sort((a, b) => a.position.compareTo(b.position));

      filledBlanks = [for (final blank in orderedBlanks) blank.label];
      answerContent = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < orderedBlanks.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    () {
                      final trimmed = orderedBlanks[i].blankLabel?.trim();
                      return (trimmed != null && trimmed.isNotEmpty)
                          ? trimmed
                          : t.learn.quizSession.blankFallback(number: i + 1);
                    }(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  MathText(
                    orderedBlanks[i].label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    } else {
      filledBlanks = null;
      answerContent = MathText(
        question.correctOption.label,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                QuizPromptText(
                  question.prompt,
                  textAlign: TextAlign.center,
                  filledBlanks: filledBlanks,
                  style: hasTable
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.labelLarge,
                ),
                const Divider(height: 24),
                answerContent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
