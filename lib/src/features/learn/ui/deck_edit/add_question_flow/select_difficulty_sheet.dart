import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class SelectDifficultySheet extends StatelessWidget {
  const SelectDifficultySheet({
    super.key,
    required this.categoryName,
    required this.onBack,
    required this.onSelectDifficulty,
    required this.onCancel,
  });

  final String categoryName;
  final VoidCallback onBack;
  final ValueChanged<QuestionDifficulty> onSelectDifficulty;
  final VoidCallback onCancel;

  static const _difficulties = [
    QuestionDifficulty.easy,
    QuestionDifficulty.medium,
    QuestionDifficulty.hard,
  ];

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
                  onPressed: onBack,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    copy.selectDifficultyTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              copy.selectDifficultySubtitle(category: categoryName),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _difficulties.length,
                itemBuilder: (context, index) {
                  final difficulty = _difficulties[index];
                  final isLast = index == _difficulties.length - 1;
                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                    child: Card.outlined(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(difficulty.localizedLabel),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => onSelectDifficulty(difficulty),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCancel,
              child: Text(t.common.actions.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
