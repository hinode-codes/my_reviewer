import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class MissedQuestionsPracticeSheet extends StatefulWidget {
  const MissedQuestionsPracticeSheet({super.key, required this.questions});

  final List<QuizQuestion> questions;

  static Future<void> show(
    BuildContext context, {
    required List<QuizQuestion> questions,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MissedQuestionsPracticeSheet(questions: questions),
    );
  }

  @override
  State<MissedQuestionsPracticeSheet> createState() =>
      _MissedQuestionsPracticeSheetState();
}

class _MissedQuestionsPracticeSheetState
    extends State<MissedQuestionsPracticeSheet> {
  int _index = 0;
  int _correctCount = 0;
  String? _selectedOptionId;

  QuizQuestion get _current => widget.questions[_index];
  bool get _hasAnswered => _selectedOptionId != null;
  bool get _isLast => _index >= widget.questions.length - 1;

  void _selectOption(String optionId) {
    if (_hasAnswered) return;
    final isCorrect = _current.options.any(
      (o) => o.id == optionId && o.role == OptionRole.correct,
    );
    setState(() {
      _selectedOptionId = optionId;
      if (isCorrect) _correctCount++;
    });
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index++;
      _selectedOptionId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.focusArea;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppPadding.all,
        0,
        AppPadding.all,
        AppPadding.all,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: t.common.actions.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  strings.practiceProgress(
                    current: _index + 1,
                    total: widget.questions.length,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                strings.practiceScore(
                  correct: _correctCount,
                  total: widget.questions.length,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.reviewDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _current.prompt,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          for (final option in _current.options) ...[
            _OptionChoiceTile(
              label: option.label,
              isSelected: option.id == _selectedOptionId,
              isCorrect: option.role == OptionRole.correct,
              revealResult: _hasAnswered,
              onTap: () => _selectOption(option.id),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _hasAnswered ? _next : null,
            child: Text(
              _isLast ? t.common.actions.close : strings.nextQuestionAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionChoiceTile extends StatelessWidget {
  const _OptionChoiceTile({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.revealResult,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool revealResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color? backgroundColor;
    Color? foregroundColor;
    IconData? trailingIcon;

    if (revealResult) {
      if (isCorrect) {
        backgroundColor = colorScheme.tertiaryContainer;
        foregroundColor = colorScheme.onTertiaryContainer;
        trailingIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        backgroundColor = colorScheme.errorContainer;
        foregroundColor = colorScheme.onErrorContainer;
        trailingIcon = Icons.cancel_rounded;
      }
    }

    return Material(
      color: backgroundColor ?? colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: revealResult ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: revealResult && (isCorrect || isSelected)
                        ? FontWeight.w600
                        : null,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 20, color: foregroundColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
