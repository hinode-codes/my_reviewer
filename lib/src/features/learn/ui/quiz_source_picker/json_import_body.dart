import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class JsonImportBody extends StatelessWidget {
  const JsonImportBody({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizSourcePickerController>();
    final pickedFileName = context.select<QuizSourcePickerController, String?>(
      (c) => c.pickedFileName,
    );
    final preview = context
        .select<QuizSourcePickerController, QuizImportParseResult?>(
          (c) => c.importPreview,
        );
    final hasTextInput = context.select<QuizSourcePickerController, bool>(
      (c) => c.hasImportTextInput,
    );
    final needsFallbackDeckName = context
        .select<QuizSourcePickerController, bool>(
          (c) => c.importNeedsFallbackDeckName,
        );
    final importError = context.select<QuizSourcePickerController, String?>(
      (c) => c.importErrorMessage,
    );

    final strings = t.learn.sourcePicker.importSection;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppPadding.all,
        AppSpacing.sm,
        AppPadding.all,
        AppPadding.all,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pickedFileName != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorScheme.primary),
              ),
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      pickedFileName,
                      style: textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.removeFile,
                    icon: const Icon(Icons.close),
                    onPressed: controller.clearPickedFile,
                  ),
                ],
              ),
            )
          else ...[
            OutlinedButton.icon(
              onPressed: () => controller.pickJsonFile(
                invalidEncodingMessage: strings.invalidFileEncoding,
              ),
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(strings.chooseFile),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: Text(
                      strings.orDivider,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.importJsonController,
                    onChanged: (_) => controller.onImportJsonChanged(),
                    minLines: 3,
                    maxLines: 9,
                    autocorrect: false,
                    enableSuggestions: false,
                    style: textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                    decoration: InputDecoration(
                      labelText: strings.label,
                      hintText: strings.hint,
                      alignLabelWithHint: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                if (hasTextInput)
                  IconButton(
                    tooltip: strings.clear,
                    icon: const Icon(Icons.close),
                    onPressed: controller.clearImportJson,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (needsFallbackDeckName) ...[
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: controller.importDeckNameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: strings.deckNameLabel,
                hintText: strings.defaultDeckName,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
          if (preview != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ImportPreviewCard(result: preview),
          ],
          if (importError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              importError,
              style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

class ImportPreviewCard extends StatelessWidget {
  const ImportPreviewCard({super.key, required this.result});

  final QuizImportParseResult result;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.sourcePicker.importSection;

    if (!result.isValid) {
      final errors = result.errors;
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colorScheme.error),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, size: 16, color: colorScheme.error),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  strings.invalidJson(n: errors.length),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ...errors
                .take(3)
                .map(
                  (issue) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${issue.path}: ${issue.message}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ),
          ],
        ),
      );
    }

    final bundle = result.bundle!;
    final deckCount = bundle.decks.isNotEmpty ? bundle.decks.length : 1;
    final questionCount = bundle.totalQuestionCount;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              Chip(
                avatar: const Icon(Icons.style_outlined, size: 16),
                label: Text(strings.previewDecks(n: deckCount)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              Chip(
                avatar: const Icon(Icons.quiz_outlined, size: 16),
                label: Text(strings.previewQuestions(n: questionCount)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
          if (bundle.decks.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              bundle.decks.map((d) => d.name).join(', '),
              style: textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (result.warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              result.warnings.first.message,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
