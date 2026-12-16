import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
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
  });

  final List<QuestionShelfEntry> entries;
  final Widget emptySliver;
  final void Function(QuizQuestion question, String categoryName) onTapQuestion;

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
  });

  final String categoryName;
  final QuestionDifficulty difficulty;
  final List<QuizQuestion> questions;
  final void Function(QuizQuestion question, String categoryName) onTapQuestion;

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
              child: _QuestionShelfCard(
                question: questions.first,
                onTap: () => onTapQuestion(questions.first, categoryName),
              ),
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
                    child: _QuestionShelfCard(
                      question: question,
                      onTap: () => onTapQuestion(question, categoryName),
                    ),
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
  const _QuestionShelfCard({required this.question, required this.onTap});

  final QuizQuestion question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.open_in_full_rounded, size: 16),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  question.prompt,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${question.options.length} choices',
                style: theme.textTheme.labelSmall,
              ),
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
