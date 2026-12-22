import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class InverseQuestionCard extends StatelessWidget {
  const InverseQuestionCard({
    super.key,
    required this.currentNumber,
    required this.totalCount,
    required this.prompt,
  });

  final int currentNumber;
  final int totalCount;
  final String prompt;

  static const Duration _animDuration = Duration(milliseconds: 250);
  static const double _badgeProtrusion = 10;
  static final RegExp _tableSeparatorLine = RegExp(
    r'^\s*\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)+\|?\s*$|^\s*\|\s*:?-{1,}:?\s*\|\s*$',
    multiLine: true,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasTable = _tableSeparatorLine.hasMatch(prompt);

    return Padding(
      padding: const EdgeInsets.only(top: _badgeProtrusion),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          AnimatedContainer(
            duration: _animDuration,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            decoration: BoxDecoration(
              color: colorScheme.inverseSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: QuizPromptText(
              prompt,
              textAlign: TextAlign.center,
              style:
                  (hasTable
                          ? theme.textTheme.bodyMedium
                          : theme.textTheme.titleLarge)
                      ?.copyWith(
                        color: colorScheme.onInverseSurface,
                        fontWeight: FontWeight.w500,
                      ),
            ),
          ),
          Positioned(
            top: -_badgeProtrusion,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorScheme.surface, width: 1),
              ),
              child: Text(
                t.learn.quizSession.questionCounter(
                  current: currentNumber,
                  total: totalCount,
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
