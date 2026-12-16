import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class SelectQuestionSheet extends StatefulWidget {
  const SelectQuestionSheet({
    super.key,
    required this.categoryName,
    required this.difficulty,
    required this.questions,
    required this.onBack,
    required this.onConfirm,
    required this.onCancel,
  });

  final String categoryName;
  final QuestionDifficulty difficulty;
  final List<QuizQuestion> questions;
  final VoidCallback onBack;
  final ValueChanged<QuizQuestion> onConfirm;
  final VoidCallback onCancel;

  @override
  State<SelectQuestionSheet> createState() => _SelectQuestionSheetState();
}

class _SelectQuestionSheetState extends State<SelectQuestionSheet> {
  QuizQuestion? _selectedQuestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.deckEdit.addFlow;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: widget.onBack,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    copy.selectQuestionTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.categoryName} · ${widget.difficulty.localizedLabel}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (widget.questions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  copy.noMatchingQuestions,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.questions.length,
                  itemBuilder: (context, index) {
                    final question = widget.questions[index];
                    final isSelected = _selectedQuestion?.id == question.id;
                    final isLast = index == widget.questions.length - 1;

                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                      child: Card.outlined(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() {
                            _selectedQuestion = question;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    question.prompt,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: widget.onCancel,
                    child: Text(t.common.actions.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _selectedQuestion == null
                        ? null
                        : () => widget.onConfirm(_selectedQuestion!),
                    child: Text(copy.confirm),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
