import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_generation_config_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_submit_status.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_inspector.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Pops `true` once the job is queued. Needs a
/// [QuizGenerationConfigController] above it, because a modal route sits
/// outside the screen's provider subtree.
class QuizGenerationSheet extends StatelessWidget {
  const QuizGenerationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<QuizGenerationConfigController>();
    final strings = t.learn.generate;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppPadding.all),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              const _SourceSummary(),
              const _QuestionCountNote(),
              const _KindChips(),
              const SizedBox(height: AppSpacing.md),
              const _DifficultyChips(),
              const SizedBox(height: AppSpacing.md),
              if (controller.asksForDeckName) ...[
                TextField(
                  controller: controller.deckNameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: strings.deckName),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                controller: controller.instructionsController,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.instructions.label,
                  hintText: strings.instructions.hint,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _SubmitError(),
              const _SubmitButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceSummary extends StatelessWidget {
  const _SourceSummary();

  @override
  Widget build(BuildContext context) {
    final summary = context
        .select<QuizGenerationConfigController, QuizSourceSummary?>(
          (c) => c.summary,
        );

    if (summary == null) {
      return const SizedBox.shrink();
    }

    final strings = t.learn.generate.source;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.pages(n: summary.pageCount)),
          if (summary.untranscribedCount > 0)
            Text(
              strings.untranscribed(n: summary.untranscribedCount),
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Read-only: the count comes from Settings.
class _QuestionCountNote extends StatelessWidget {
  const _QuestionCountNote();

  @override
  Widget build(BuildContext context) {
    final count = context.read<QuizGenerationConfigController>().questionCount;
    final strings = t.learn.generate;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.questionCount(n: count)),
          Text(
            strings.questionCountHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _KindChips extends StatelessWidget {
  const _KindChips();

  @override
  Widget build(BuildContext context) {
    final selected = context
        .select<QuizGenerationConfigController, Set<QuestionKind>>(
          (c) => c.kinds,
        );

    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final kind in QuestionKind.values)
          FilterChip(
            label: Text(switch (kind) {
              QuestionKind.multipleChoice =>
                t.learn.generate.kinds.multipleChoice,
              QuestionKind.trueFalse => t.learn.generate.kinds.trueFalse,
            }),
            selected: selected.contains(kind),
            onSelected: (_) => context
                .read<QuizGenerationConfigController>()
                .toggleKind(kind),
          ),
      ],
    );
  }
}

class _DifficultyChips extends StatelessWidget {
  const _DifficultyChips();

  @override
  Widget build(BuildContext context) {
    final selected = context
        .select<QuizGenerationConfigController, QuestionDifficulty?>(
          (c) => c.difficulty,
        );
    final strings = t.learn.generate.difficulty;

    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        ChoiceChip(
          label: Text(strings.any),
          selected: selected == null,
          onSelected: (_) => context.read<QuizGenerationConfigController>().setDifficulty(null),
        ),
        for (final difficulty in QuestionDifficulty.values)
          ChoiceChip(
            label: Text(switch (difficulty) {
              QuestionDifficulty.easy => strings.easy,
              QuestionDifficulty.medium => strings.medium,
              QuestionDifficulty.hard => strings.hard,
            }),
            selected: selected == difficulty,
            onSelected: (_) => context.read<QuizGenerationConfigController>().setDifficulty(difficulty),
          ),
      ],
    );
  }
}

class _SubmitError extends StatelessWidget {
  const _SubmitError();

  @override
  Widget build(BuildContext context) {
    final status = context
        .select<QuizGenerationConfigController, QuizSubmitStatus>(
          (c) => c.submitStatus,
        );

    if (status != QuizSubmitStatus.failed) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        t.learn.generate.errors.queue,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton();

  @override
  Widget build(BuildContext context) {
    final status = context
        .select<QuizGenerationConfigController, QuizSubmitStatus>(
          (c) => c.submitStatus,
        );
    final canSubmit = context.select<QuizGenerationConfigController, bool>(
      (c) => c.canSubmit,
    );

    final isSubmitting = status == QuizSubmitStatus.submitting;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: canSubmit && !isSubmitting ? () => _submit(context) : null,
        child: isSubmitting
            ? CircularProgressIndicator.adaptive(
                semanticsLabel: t.common.status.loading,
              )
            : Text(t.learn.generate.actions.generate),
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final navigator = Navigator.of(context);

    await context.read<QuizGenerationConfigController>().submit();

    if (context.read<QuizGenerationConfigController>().submitStatus == QuizSubmitStatus.submitted) {
      navigator.pop(true);
    }
  }
}