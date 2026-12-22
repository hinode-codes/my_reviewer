import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_generation_config_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_submit_status.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_inspector.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Generate flow, step 2 of 2: options for the job, then queue it. Needs a
/// [QuizGenerationConfigController] above it (the route provides one).
class QuizCreateGenerateOptionsScreen extends StatefulWidget {
  const QuizCreateGenerateOptionsScreen({super.key, required this.onQueued});

  /// Called once the job is queued.
  final VoidCallback onQueued;

  @override
  State<QuizCreateGenerateOptionsScreen> createState() =>
      _QuizCreateGenerateOptionsScreenState();
}

class _QuizCreateGenerateOptionsScreenState
    extends State<QuizCreateGenerateOptionsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizGenerationConfigController>();
    final strings = t.learn.generate;
    final textTheme = Theme.of(context).textTheme;
    final optionsStrings = t.learn.create.generateOptions;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(optionsStrings.title)),
      body: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          primary: false,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.all(AppPadding.all),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                optionsStrings.subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _SummaryChips(),
              const SizedBox(height: AppSpacing.md),
              Text(strings.instructions.label, style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: controller.instructionsController,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.instructions.label,
                  hintText: strings.instructions.hint,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _KindCheckboxes(),
              const SizedBox(height: AppSpacing.md),
              const _DifficultyRadios(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppPadding.all,
            AppSpacing.sm,
            AppPadding.all,
            AppPadding.all,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SubmitError(),
              _SubmitButton(onQueued: widget.onQueued),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryChips extends StatelessWidget {
  const _SummaryChips();

  @override
  Widget build(BuildContext context) {
    final summary = context
        .select<QuizGenerationConfigController, QuizSourceSummary?>(
          (c) => c.summary,
        );
    final count = context.select<QuizGenerationConfigController, int>(
      (c) => c.questionCount,
    );

    final strings = t.learn.generate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            if (summary != null)
              Chip(
                avatar: const Icon(Icons.description_outlined, size: 16),
                label: Text(strings.source.pages(n: summary.pageCount)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            Chip(
              avatar: const Icon(Icons.quiz_outlined, size: 16),
              label: Text(strings.questionCount(n: count)),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ],
    );
  }
}

class _KindCheckboxes extends StatelessWidget {
  const _KindCheckboxes();

  @override
  Widget build(BuildContext context) {
    final selected = context
        .select<QuizGenerationConfigController, Set<QuestionKind>>(
          (c) => c.kinds,
        );
    final strings = t.learn.generate.kinds;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.label, style: textTheme.labelLarge),
        const SizedBox(height: 2),
        for (final kind in QuestionKind.values)
          _CompactOptionRow(
            label: switch (kind) {
              QuestionKind.multipleChoice => strings.multipleChoice,
              QuestionKind.trueFalse => strings.trueFalse,
              QuestionKind.identification => strings.identification,
              QuestionKind.fillInTheBlank => strings.fillInTheBlank,
            },
            control: Checkbox(
              value: selected.contains(kind),
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (_) => context
                  .read<QuizGenerationConfigController>()
                  .toggleKind(kind),
            ),
            onTap: () =>
                context.read<QuizGenerationConfigController>().toggleKind(kind),
          ),
      ],
    );
  }
}

class _DifficultyRadios extends StatelessWidget {
  const _DifficultyRadios();

  @override
  Widget build(BuildContext context) {
    final selected = context
        .select<QuizGenerationConfigController, QuestionDifficulty?>(
          (c) => c.difficulty,
        );
    final strings = t.learn.generate.difficulty;
    final textTheme = Theme.of(context).textTheme;

    final options = <(QuestionDifficulty?, String)>[
      (null, strings.any),
      for (final difficulty in QuestionDifficulty.values)
        (
          difficulty,
          switch (difficulty) {
            QuestionDifficulty.easy => strings.easy,
            QuestionDifficulty.medium => strings.medium,
            QuestionDifficulty.hard => strings.hard,
          },
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.label, style: textTheme.labelLarge),
        const SizedBox(height: 2),
        RadioGroup<QuestionDifficulty?>(
          groupValue: selected,
          onChanged: (v) =>
              context.read<QuizGenerationConfigController>().setDifficulty(v),
          child: Column(
            children: [
              for (final (value, label) in options)
                _CompactOptionRow(
                  label: label,
                  control: Radio<QuestionDifficulty?>(
                    value: value,
                    visualDensity: const VisualDensity(
                      horizontal: -4,
                      vertical: -4,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onTap: () => context
                      .read<QuizGenerationConfigController>()
                      .setDifficulty(value),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactOptionRow extends StatelessWidget {
  const _CompactOptionRow({
    required this.label,
    required this.control,
    required this.onTap,
  });

  final String label;
  final Widget control;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            control,
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        t.learn.generate.errors.queue,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.onQueued});

  final VoidCallback onQueued;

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
    final controller = context.read<QuizGenerationConfigController>();

    await controller.submit();

    if (!context.mounted) {
      return;
    }

    if (controller.submitStatus == QuizSubmitStatus.submitted) {
      onQueued();
    }
  }
}
