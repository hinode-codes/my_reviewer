import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_existing_questions_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_existing_question.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class ExistingQuestionsPickerBody extends StatelessWidget {
  const ExistingQuestionsPickerBody({super.key});

  String _difficultyLabel(QuestionDifficulty difficulty) {
    final labels = t.learn.quizSession.results.difficulty;
    return switch (difficulty) {
      QuestionDifficulty.easy => labels.easy,
      QuestionDifficulty.medium => labels.medium,
      QuestionDifficulty.hard => labels.hard,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizExistingQuestionsController>();
    final isLoading = context.select<QuizExistingQuestionsController, bool>(
      (c) => c.isLoadingExistingQuestions,
    );
    final loadError = context.select<QuizExistingQuestionsController, Object?>(
      (c) => c.existingQuestionsError,
    );
    final totalAvailable = context.select<QuizExistingQuestionsController, int>(
      (c) => c.existingQuestions.length,
    );
    final isAppending = context.select<QuizExistingQuestionsController, bool>(
      (c) => c.targetDeckId != null,
    );
    final filtered = context
        .select<
          QuizExistingQuestionsController,
          List<SelectableExistingQuestion>
        >((c) => c.filteredExistingQuestions);
    final selectedIds = context
        .select<QuizExistingQuestionsController, Set<String>>(
          (c) => c.selectedQuestionIds,
        );
    final categories = context
        .select<
          QuizExistingQuestionsController,
          List<({String id, String name})>
        >((c) => c.existingCategories);
    final hasUncategorized = context
        .select<QuizExistingQuestionsController, bool>(
          (c) => c.hasUncategorizedExistingQuestions,
        );
    final selectedCategoryKey = context
        .select<QuizExistingQuestionsController, String?>(
          (c) => c.selectedCategoryKey,
        );
    final selectedDifficulty = context
        .select<QuizExistingQuestionsController, QuestionDifficulty?>(
          (c) => c.selectedDifficulty,
        );
    final hasSearchText = context.select<QuizExistingQuestionsController, bool>(
      (c) => c.existingSearchController.text.isNotEmpty,
    );
    final errorMessage = context
        .select<QuizExistingQuestionsController, String?>(
          (c) => c.manualDeckErrorMessage,
        );

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.sourcePicker.existingSection;
    final diffFilters = t.learn.generate.difficulty;
    final showCategoryChips =
        categories.length >= 2 || (categories.isNotEmpty && hasUncategorized);

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppPadding.all),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (loadError != null) {
      return Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.loadFailed,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () =>
                    unawaited(controller.reloadExistingQuestions()),
                child: Text(t.common.actions.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (totalAvailable == 0) {
      return Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.quiz_outlined,
                size: 40,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isAppending
                    ? t.learn.deckEdit.questionsSection.allQuestionsAdded
                    : strings.emptyBank,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppPadding.all,
            AppSpacing.md,
            AppPadding.all,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller.existingSearchController,
                onChanged: (_) => controller.onExistingSearchChanged(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: strings.searchHint,
                  isDense: true,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: hasSearchText
                      ? IconButton(
                          tooltip: strings.clear,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: controller.clearExistingSearch,
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(diffFilters.any),
                      selected: selectedDifficulty == null,
                      showCheckmark: false,
                      onSelected: (_) =>
                          controller.setExistingDifficultyFilter(null),
                    ),
                    for (final diff in QuestionDifficulty.values) ...[
                      const SizedBox(width: AppSpacing.xs),
                      ChoiceChip(
                        label: Text(_difficultyLabel(diff)),
                        selected: selectedDifficulty == diff,
                        showCheckmark: false,
                        onSelected: (_) =>
                            controller.setExistingDifficultyFilter(diff),
                      ),
                    ],
                  ],
                ),
              ),
              if (showCategoryChips) ...[
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(strings.allCategories),
                        selected: selectedCategoryKey == null,
                        showCheckmark: false,
                        onSelected: (_) =>
                            controller.setExistingCategoryFilter(null),
                      ),
                      for (final cat in categories) ...[
                        const SizedBox(width: AppSpacing.xs),
                        ChoiceChip(
                          label: Text(cat.name),
                          selected: selectedCategoryKey == cat.id,
                          showCheckmark: false,
                          onSelected: (_) =>
                              controller.setExistingCategoryFilter(cat.id),
                        ),
                      ],
                      if (hasUncategorized) ...[
                        const SizedBox(width: AppSpacing.xs),
                        ChoiceChip(
                          label: Text(t.learn.questionBank.uncategorized),
                          selected:
                              selectedCategoryKey ==
                              QuizExistingQuestionsController
                                  .uncategorizedCategoryKey,
                          showCheckmark: false,
                          onSelected: (_) =>
                              controller.setExistingCategoryFilter(
                                QuizExistingQuestionsController
                                    .uncategorizedCategoryKey,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Text(
                    strings.selectedCount(n: selectedIds.length),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (filtered.isNotEmpty)
                    TextButton(
                      onPressed: controller.selectAllFilteredQuestions,
                      child: Text(strings.selectAll),
                    ),
                  if (selectedIds.isNotEmpty)
                    TextButton(
                      onPressed: controller.clearSelectedQuestions,
                      child: Text(strings.clear),
                    ),
                ],
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  errorMessage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppPadding.all),
                  child: Center(
                    child: Text(
                      strings.noMatches,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppPadding.all,
                    AppSpacing.xs,
                    AppPadding.all,
                    AppSpacing.sm,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final isSelected = selectedIds.contains(item.id);
                    final categoryLabel =
                        (item.categoryName == null ||
                            item.categoryName!.trim().isEmpty)
                        ? t.learn.questionBank.uncategorized
                        : item.categoryName!;

                    return _SelectableQuestionTile(
                      prompt: item.prompt,
                      categoryLabel: categoryLabel,
                      difficultyLabel: _difficultyLabel(item.difficulty),
                      isSelected: isSelected,
                      onTap: () => controller.toggleExistingQuestion(item.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SelectableQuestionTile extends StatelessWidget {
  const _SelectableQuestionTile({
    required this.prompt,
    required this.categoryLabel,
    required this.difficultyLabel,
    required this.isSelected,
    required this.onTap,
  });

  final String prompt;
  final String categoryLabel;
  final String difficultyLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.35)
          : colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => onTap(),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prompt,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _MetaTag(label: categoryLabel),
                        _MetaTag(label: difficultyLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
