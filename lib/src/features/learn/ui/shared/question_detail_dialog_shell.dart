import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/deck_profile_row.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class QuestionDetailDialogShell extends StatelessWidget {
  const QuestionDetailDialogShell({
    super.key,
    required this.question,
    required this.categoryName,
    required this.owningDecksFuture,
    required this.headerActions,
    this.ownedDecksFooter,
  });

  final QuizQuestion question;
  final String categoryName;
  final Future<List<QuizDeck>> owningDecksFuture;
  final List<Widget> headerActions;
  final Widget? ownedDecksFooter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.deckEdit.questionDialog;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final viewportHeight = MediaQuery.sizeOf(context).height;

    final displayOptions = question.kind == QuestionKind.fillInTheBlank
        ? (List.of(question.options)
            ..sort((a, b) => a.position.compareTo(b.position)))
        : question.options;

    final answersHeading = switch (question.kind) {
      QuestionKind.multipleChoice ||
      QuestionKind.trueFalse => copy.choicesLabel,
      QuestionKind.identification => copy.answerLabel,
      QuestionKind.fillInTheBlank => copy.blanksLabel,
    };

    return Dialog(
      insetPadding: EdgeInsets.all(isLandscape ? 8 : 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isLandscape ? double.infinity : 480,
          maxHeight: isLandscape ? double.infinity : viewportHeight * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                  const Spacer(),
                  ...headerActions,
                ],
              ),
              const Divider(height: 32),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetadataChip(label: categoryName),
                  _MetadataChip(label: question.difficulty.localizedLabel),
                  _MetadataChip(label: question.kind.localizedLabel),
                ],
              ),
              const SizedBox(height: 24),
              Flexible(
                child: FutureBuilder<List<QuizDeck>>(
                  future: owningDecksFuture,
                  builder: (context, snapshot) {
                    final decks = snapshot.data;

                    return CustomScrollView(
                      shrinkWrap: true,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              QuizPromptText(
                                question.prompt,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                answersHeading,
                                style: theme.textTheme.labelLarge,
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        SliverList.builder(
                          itemCount: displayOptions.length,
                          itemBuilder: (context, index) {
                            final option = displayOptions[index];
                            final isLast = index == displayOptions.length - 1;
                            final trimmedBlank = option.blankLabel?.trim();
                            final leadingLabel =
                                question.kind == QuestionKind.fillInTheBlank
                                ? ((trimmedBlank != null &&
                                          trimmedBlank.isNotEmpty)
                                      ? trimmedBlank
                                      : t.learn.quizSession.blankFallback(
                                          number: index + 1,
                                        ))
                                : null;

                            return Padding(
                              padding: EdgeInsets.only(bottom: isLast ? 0 : 4),
                              child: _OptionTile(
                                label: option.label,
                                leadingLabel: leadingLabel,
                                isCorrect: option.role == OptionRole.correct,
                              ),
                            );
                          },
                        ),
                        const SliverToBoxAdapter(child: Divider(height: 24)),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              copy.ownedByLabel,
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ),
                        if (decks == null)
                          const SliverToBoxAdapter(
                            child: SizedBox(
                              height: 32,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (decks.isEmpty)
                          SliverToBoxAdapter(
                            child: Text(
                              copy.notInAnySavedDeck,
                              style: theme.textTheme.bodySmall,
                            ),
                          )
                        else ...[
                          SliverList.builder(
                            itemCount: decks.length,
                            itemBuilder: (context, index) {
                              final isLast = index == decks.length - 1;
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DeckProfileRow(deck: decks[index]),
                                  if (!isLast) const Divider(height: 16),
                                ],
                              );
                            },
                          ),
                          if (ownedDecksFooter != null)
                            SliverToBoxAdapter(child: ownedDecksFooter),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: Theme.of(context).textTheme.labelSmall),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.isCorrect,
    this.leadingLabel,
  });

  final String label;
  final bool isCorrect;
  final String? leadingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              isCorrect
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leadingLabel != null) ...[
                    Text(
                      leadingLabel!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  MathText(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isCorrect
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
