// lib/src/features/learn/ui/quiz_source_picker_sheet.dart
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/ui/generate_quiz_flow.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Opens a modal sheet to pick scanned documents (or paste notes) and chains
/// straight into [GenerateQuizFlow.run].
abstract final class QuizSourcePickerFlow {
  static Future<bool> run(BuildContext context) async {
    final controller = QuizSourcePickerController();
    final QuizGenerationSource? source;

    try {
      source = await showModalBottomSheet<QuizGenerationSource>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const QuizSourcePickerSheet(),
        ),
      );
    } finally {
      controller.dispose();
    }

    if (source == null || !context.mounted) {
      return false;
    }

    return GenerateQuizFlow.run(context, source: source);
  }
}

class QuizSourcePickerSheet extends StatelessWidget {
  const QuizSourcePickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppPadding.all,
                  AppPadding.all,
                  AppPadding.all,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.learn.sourcePicker.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const _SourceTabSelector(),
                  ],
                ),
              ),
              Expanded(
                child: switch (tab) {
                  QuizSourceTab.documents => _DocumentGroupsList(
                      scrollController: scrollController,
                    ),
                  QuizSourceTab.notes => _NotesInputBody(
                      scrollController: scrollController,
                    ),
                },
              ),
              const _ContinueFooter(),
            ],
          ),
        );
      },
    );
  }
}

class _SourceTabSelector extends StatelessWidget {
  const _SourceTabSelector();

  @override
  Widget build(BuildContext context) {
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );
    final strings = t.learn.sourcePicker.tabs;

    return SegmentedButton<QuizSourceTab>(
      segments: [
        ButtonSegment(
          value: QuizSourceTab.documents,
          icon: const Icon(Icons.document_scanner_outlined),
          label: Text(strings.documents),
        ),
        ButtonSegment(
          value: QuizSourceTab.notes,
          icon: const Icon(Icons.notes_outlined),
          label: Text(strings.notes),
        ),
      ],
      selected: {tab},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          context.read<QuizSourcePickerController>().setTab(selection.first);
        }
      },
    );
  }
}

class _DocumentGroupsList extends StatelessWidget {
  const _DocumentGroupsList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<QuizSourcePickerController, bool>(
      (c) => c.isLoading,
    );
    final error = context.select<QuizSourcePickerController, Object?>(
      (c) => c.loadError,
    );
    final groups = context
        .select<QuizSourcePickerController, List<SelectableGroupItem>>(
          (c) => c.groups,
        );

    if (isLoading) {
      return Center(
        child: CircularProgressIndicator.adaptive(
          semanticsLabel: t.common.status.loading,
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.all),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.learn.sourcePicker.errors.loadFailed,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () =>
                    context.read<QuizSourcePickerController>().reload(),
                child: Text(t.common.actions.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.all),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.folder_open_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                t.learn.sourcePicker.empty.title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                t.learn.sourcePicker.empty.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: AppPadding.all,
        vertical: AppSpacing.sm,
      ),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _GroupSelectionCard(
        group: groups[index],
      ),
    );
  }
}

class _GroupSelectionCard extends StatelessWidget {
  const _GroupSelectionCard({required this.group});

  final SelectableGroupItem group;

  @override
  Widget build(BuildContext context) {
    final selectedGroupId =
        context.select<QuizSourcePickerController, String?>(
      (c) => c.selectedGroupId,
    );
    final selectedDocIds =
        context.select<QuizSourcePickerController, Set<String>>(
      (c) => c.selectedDocIds,
    );
    final isExpanded = context.select<QuizSourcePickerController, bool>(
      (c) => c.expandedGroupIds.contains(group.groupId),
    );

    final isWholeGroupSelected = selectedGroupId == group.groupId;
    final selectedPagesInGroup = isWholeGroupSelected
        ? group.pageCount
        : group.pages.where((p) => selectedDocIds.contains(p.docId)).length;
    final hasAnySelection = selectedPagesInGroup > 0;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: hasAnySelection
          ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasAnySelection
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: hasAnySelection ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context
                .read<QuizSourcePickerController>()
                .toggleWholeGroup(group.groupId),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Checkbox(
                    value: isWholeGroupSelected
                        ? true
                        : (selectedPagesInGroup > 0 ? null : false),
                    tristate: true,
                    onChanged: (_) => context
                        .read<QuizSourcePickerController>()
                        .toggleWholeGroup(group.groupId),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t.learn.sourcePicker.groupMeta(
                            pages: group.pageCount,
                            transcribed: group.transcribedCount,
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (group.pageCount > 1)
                    IconButton(
                      tooltip: t.learn.sourcePicker.actions.pickPages,
                      icon: Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                      ),
                      onPressed: () => context
                          .read<QuizSourcePickerController>()
                          .toggleExpandedGroup(group.groupId),
                    ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (var i = 0; i < group.pages.length; i++)
                    _PageThumbnailChip(
                      page: group.pages[i],
                      pageNumber: i + 1,
                      isSelected: isWholeGroupSelected ||
                          selectedDocIds.contains(group.pages[i].docId),
                      onTap: () => context
                          .read<QuizSourcePickerController>()
                          .togglePage(group, group.pages[i].docId),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PageThumbnailChip extends StatelessWidget {
  const _PageThumbnailChip({
    required this.page,
    required this.pageNumber,
    required this.isSelected,
    required this.onTap,
  });

  final SelectablePageItem page;
  final int pageNumber;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 76,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Image.file(
                    File(page.thumbnailAbsolutePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.description_outlined),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: isSelected
                        ? colorScheme.primary
                        : colorScheme.surface.withValues(alpha: 0.85),
                    child: Icon(
                      isSelected ? Icons.check : Icons.circle_outlined,
                      size: 14,
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (page.isTranscribed)
                  Positioned(
                    bottom: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        Icons.text_snippet_outlined,
                        size: 12,
                        color: colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              child: Text(
                'P.$pageNumber',
                style: Theme.of(context).textTheme.labelSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotesInputBody extends StatelessWidget {
  const _NotesInputBody({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<QuizSourcePickerController>();
    final strings = t.learn.sourcePicker.notesInput;

    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.all(AppPadding.all),
      child: TextField(
        controller: controller.notesController,
        onChanged: (_) => controller.onNotesChanged(),
        minLines: 8,
        maxLines: 14,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: strings.label,
          hintText: strings.hint,
          alignLabelWithHint: true,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _ContinueFooter extends StatelessWidget {
  const _ContinueFooter();

  @override
  Widget build(BuildContext context) {
    final canContinue = context.select<QuizSourcePickerController, bool>(
      (c) => c.canContinue,
    );
    final selectedPages = context.select<QuizSourcePickerController, int>(
      (c) => c.selectedPageCount,
    );
    final tab = context.select<QuizSourcePickerController, QuizSourceTab>(
      (c) => c.tab,
    );

    final label = tab == QuizSourceTab.documents && selectedPages > 0
        ? t.learn.sourcePicker.actions.continueWithPages(n: selectedPages)
        : t.learn.sourcePicker.actions.continueNext;

    return Padding(
      padding: const EdgeInsets.all(AppPadding.all),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: canContinue
              ? () {
                  final source =
                      context.read<QuizSourcePickerController>().buildSource();
                  Navigator.of(context).pop(source);
                }
              : null,
          child: Text(label),
        ),
      ),
    );
  }
}