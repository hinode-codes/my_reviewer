import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_source_picker/group_selection_card.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class DocumentGroupsList extends StatefulWidget {
  const DocumentGroupsList({super.key});

  @override
  State<DocumentGroupsList> createState() => _DocumentGroupsListState();
}

class _DocumentGroupsListState extends State<DocumentGroupsList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: CircularProgressIndicator.adaptive(
            semanticsLabel: t.common.status.loading,
          ),
        ),
      );
    }

    if (error != null) {
      return Center(
        heightFactor: 1,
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
      );
    }

    if (groups.isEmpty) {
      return Center(
        heightFactor: 1,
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
      );
    }

    final maxListHeight = (MediaQuery.sizeOf(context).height * 0.45).clamp(
      220.0,
      440.0,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxListHeight),
      child: Scrollbar(
        controller: _scrollController,
        child: ListView.separated(
          controller: _scrollController,
          primary: false,
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: groups.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) =>
              GroupSelectionCard(group: groups[index]),
        ),
      ),
    );
  }
}
