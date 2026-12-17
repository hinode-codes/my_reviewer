import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/settings/ui/math_text.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.index,
    required this.option,
    required this.isAnswered,
    required this.isChosen,
    required this.onTap,
  });

  final int index;
  final QuestionOption option;
  final bool isAnswered;
  final bool isChosen;
  final VoidCallback onTap;

  static const Duration _animDuration = Duration(milliseconds: 250);

  static const List<Color> _lightBackgrounds = [
    Color(0xFFE0F2FE),
    Color(0xFFEDE9FE),
    Color(0xFFFEF3C7),
    Color(0xFFFCE7F3),
  ];

  static const List<Color> _lightBorders = [
    Color(0xFF0284C7),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFFDB2777),
  ];

  static const List<Color> _darkBackgrounds = [
    Color(0xFF0C4A6E),
    Color(0xFF3B0764),
    Color(0xFF78350F),
    Color(0xFF831843),
  ];

  static const List<Color> _darkBorders = [
    Color(0xFF38BDF8),
    Color(0xFFC084FC),
    Color(0xFFFBBF24),
    Color(0xFFF472B6),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCorrect = option.role == OptionRole.correct;

    final Color bgColor;
    final Color borderColor;
    final Color fgColor;

    if (!isAnswered) {
      final paletteIndex = index % _lightBackgrounds.length;
      bgColor = isDark
          ? _darkBackgrounds[paletteIndex]
          : _lightBackgrounds[paletteIndex];
      borderColor = isDark
          ? _darkBorders[paletteIndex]
          : _lightBorders[paletteIndex];
      fgColor = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    } else if (isCorrect) {
      bgColor = isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7);
      borderColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
      fgColor = isDark ? const Color(0xFFF0FDF4) : const Color(0xFF052E16);
    } else {
      bgColor = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);
      borderColor = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      fgColor = isDark ? const Color(0xFFFEF2F2) : const Color(0xFF450A0A);
    }

    final optionLetter = String.fromCharCode(65 + index);
    final strings = t.learn.quizSession;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: _animDuration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: isChosen ? 3 : 2),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: isAnswered ? null : onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: borderColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        optionLetter,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fgColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MathText(
                        option.label,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: fgColor,
                        ),
                      ),
                    ),
                    if (isAnswered) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 20,
                        color: borderColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isAnswered && isChosen)
          Positioned(
            top: -8,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: borderColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                strings.yourChoiceBadge,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: isDark ? const Color(0xFF090D16) : Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
