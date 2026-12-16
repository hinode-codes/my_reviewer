// lib/src/features/learn/ui/quiz_generation_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_generation_config_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_submit_status.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_inspector.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Pops `true` once the job is queued, or `false` when navigating back. Needs
/// a [QuizGenerationConfigController] above it, because a modal route sits
/// outside the screen's provider subtree.
class QuizGenerationSheet extends StatefulWidget {
  const QuizGenerationSheet({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<QuizGenerationSheet> createState() => _QuizGenerationSheetState();
}

class _QuizGenerationSheetState extends State<QuizGenerationSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asksForDeckName = context
        .select<QuizGenerationConfigController, bool>((c) => c.asksForDeckName);
    final controller = context.read<QuizGenerationConfigController>();
    final strings = t.learn.generate;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    if (widget.onBack != null) {
                      widget.onBack!();
                    } else {
                      Navigator.of(context).pop(false);
                    }
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(strings.title, style: textTheme.titleLarge),
                ),
              ],
            ),
            Flexible(
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  primary: false,
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppPadding.all,
                    AppSpacing.lg,
                    AppPadding.all,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Pages & Question count as compact chips
                      const _SummaryChips(),
                      const SizedBox(height: AppSpacing.md),

                      if (asksForDeckName) ...[
                        Text(strings.deckName, style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.xs),
                        TextField(
                          controller: controller.deckNameController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: strings.deckName,
                            hintText: strings.deckNameHint,
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],

                      Text(
                        strings.instructions.label,
                        style: textTheme.labelLarge,
                      ),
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

                      // 3. Question kinds as labeled checkboxes
                      const _KindCheckboxes(),
                      const SizedBox(height: AppSpacing.md),

                      // 4. Difficulty as labeled radio buttons
                      const _DifficultyRadios(),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppPadding.all,
                AppSpacing.sm,
                AppPadding.all,
                AppPadding.all,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_SubmitError(), _SubmitButton()],
              ),
            ),
          ],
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
    final controller = context.read<QuizGenerationConfigController>();

    await controller.submit();

    if (!context.mounted) {
      return;
    }

    if (controller.submitStatus == QuizSubmitStatus.submitted) {
      navigator.pop(true);
    }
  }
}
