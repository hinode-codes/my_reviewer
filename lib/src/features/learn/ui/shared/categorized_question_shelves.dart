import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

sealed class QuestionShelfEntry {
  const QuestionShelfEntry();
}

final class QuestionCategoryHeaderEntry extends QuestionShelfEntry {
  const QuestionCategoryHeaderEntry({
    required this.categoryName,
    required this.isFirstCategory,
  });

  final String categoryName;
  final bool isFirstCategory;
}

final class QuestionDifficultyShelfEntry extends QuestionShelfEntry {
  const QuestionDifficultyShelfEntry({
    required this.categoryName,
    required this.difficulty,
    required this.questions,
  });

  final String categoryName;
  final QuestionDifficulty difficulty;
  final List<QuizQuestion> questions;
}

List<QuestionShelfEntry> buildCategorizedQuestionEntries({
  required Iterable<QuizQuestion> questions,
  required String Function(String? categoryId, {String fallback})
  resolveCategoryName,
  required String uncategorizedLabel,
}) {
  final byCategory = <String?, List<QuizQuestion>>{};
  for (final question in questions) {
    (byCategory[question.categoryId] ??= []).add(question);
  }

  final sortedKeys = byCategory.keys.toList()
    ..sort((a, b) {
      if (a == null) return 1;
      if (b == null) return -1;
      final nameA = resolveCategoryName(a, fallback: uncategorizedLabel);
      final nameB = resolveCategoryName(b, fallback: uncategorizedLabel);
      return nameA.toLowerCase().compareTo(nameB.toLowerCase());
    });

  const difficultyOrder = [
    QuestionDifficulty.easy,
    QuestionDifficulty.medium,
    QuestionDifficulty.hard,
  ];

  final entries = <QuestionShelfEntry>[];
  for (var i = 0; i < sortedKeys.length; i++) {
    final categoryId = sortedKeys[i];
    final categoryQuestions = byCategory[categoryId]!;
    final categoryName = resolveCategoryName(
      categoryId,
      fallback: uncategorizedLabel,
    );

    entries.add(
      QuestionCategoryHeaderEntry(
        categoryName: categoryName,
        isFirstCategory: i == 0,
      ),
    );

    for (final difficulty in difficultyOrder) {
      final matching = [
        for (final q in categoryQuestions)
          if (q.difficulty == difficulty) q,
      ];
      if (matching.isNotEmpty) {
        entries.add(
          QuestionDifficultyShelfEntry(
            categoryName: categoryName,
            difficulty: difficulty,
            questions: matching,
          ),
        );
      }
    }
  }

  return entries;
}

class SliverCategorizedQuestionShelves extends StatelessWidget {
  const SliverCategorizedQuestionShelves({
    super.key,
    required this.entries,
    required this.emptySliver,
    required this.onTapQuestion,
    this.isSelectionActive = false,
    this.questionWrapper,
  });

  final List<QuestionShelfEntry> entries;
  final Widget emptySliver;
  final void Function(QuizQuestion question, String categoryName) onTapQuestion;
  final bool isSelectionActive;
  final Widget Function(
    BuildContext context,
    QuizQuestion question,
    Widget child,
  )?
  questionWrapper;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return emptySliver;
    }

    return SliverList.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return switch (entries[index]) {
          QuestionCategoryHeaderEntry(
            :final categoryName,
            :final isFirstCategory,
          ) =>
            Padding(
              padding: EdgeInsets.fromLTRB(16, isFirstCategory ? 0 : 24, 16, 8),
              child: Text(
                categoryName,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          QuestionDifficultyShelfEntry(
            :final categoryName,
            :final difficulty,
            :final questions,
          ) =>
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _DifficultyShelf(
                categoryName: categoryName,
                difficulty: difficulty,
                questions: questions,
                onTapQuestion: onTapQuestion,
                isSelectionActive: isSelectionActive,
                questionWrapper: questionWrapper,
              ),
            ),
        };
      },
    );
  }
}

class _DifficultyShelf extends StatelessWidget {
  const _DifficultyShelf({
    required this.categoryName,
    required this.difficulty,
    required this.questions,
    required this.onTapQuestion,
    required this.isSelectionActive,
    this.questionWrapper,
  });

  final String categoryName;
  final QuestionDifficulty difficulty;
  final List<QuizQuestion> questions;
  final void Function(QuizQuestion question, String categoryName) onTapQuestion;
  final bool isSelectionActive;
  final Widget Function(
    BuildContext context,
    QuizQuestion question,
    Widget child,
  )?
  questionWrapper;

  Widget _buildCard(BuildContext context, QuizQuestion question) {
    final card = _QuestionShelfCard(
      question: question,
      isSelectionActive: isSelectionActive,
      onTap: () => onTapQuestion(question, categoryName),
    );
    return questionWrapper?.call(context, question, card) ?? card;
  }

  @override
  Widget build(BuildContext context) {
    final isSolo = questions.length == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            difficulty.localizedLabel,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        if (isSolo)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 168,
              width: double.infinity,
              child: _buildCard(context, questions.first),
            ),
          )
        else
          SizedBox(
            height: 184,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final isLast = index == questions.length - 1;
                final question = questions[index];
                return Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _buildCard(context, question),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _QuestionShelfCard extends StatelessWidget {
  const _QuestionShelfCard({
    required this.question,
    required this.onTap,
    this.isSelectionActive = false,
  });

  final QuizQuestion question;
  final VoidCallback onTap;
  final bool isSelectionActive;

  String _footerLabel(QuizQuestion question) => switch (question.kind) {
    QuestionKind.multipleChoice ||
    QuestionKind.trueFalse => '${question.options.length} choices',
    QuestionKind.identification => question.kind.localizedLabel,
    QuestionKind.fillInTheBlank =>
      question.options.length == 1
          ? '1 blank'
          : '${question.options.length} blanks',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isSelectionActive ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSelectionActive)
                const SizedBox(height: 16)
              else
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.open_in_full_outlined, size: 16),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: IgnorePointer(
                  child: ClipRect(
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.72, 1.0],
                      ).createShader(bounds),
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: SizedBox(
                          width: double.infinity,
                          child: QuizPromptText(
                            question.prompt,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(_footerLabel(question), style: theme.textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

extension QuestionDifficultyDisplay on QuestionDifficulty {
  String get localizedLabel => switch (this) {
    QuestionDifficulty.easy => t.learn.generate.difficulty.easy,
    QuestionDifficulty.medium => t.learn.generate.difficulty.medium,
    QuestionDifficulty.hard => t.learn.generate.difficulty.hard,
  };
}

extension QuestionKindDisplay on QuestionKind {
  String get localizedLabel => switch (this) {
    QuestionKind.multipleChoice => t.learn.generate.kinds.multipleChoice,
    QuestionKind.trueFalse => t.learn.generate.kinds.trueFalse,
    QuestionKind.identification => t.learn.generate.kinds.identification,
    QuestionKind.fillInTheBlank => t.learn.generate.kinds.fillInTheBlank,
  };
}
