import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

class StatsSelectionHeader extends StatelessWidget {
  const StatsSelectionHeader({
    super.key,
    required this.title,
    required this.selection,
    required this.onDeletePressed,
  });

  final String title;
  final SelectableItems<Object?> selection;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => switch (selection.mode) {
        SelectionMode.inactive => _InactiveHeaderRow(
          title: title,
          selection: selection,
        ),
        SelectionMode.active => _ActiveHeaderRow(
          selection: selection,
          onDeletePressed: onDeletePressed,
        ),
      },
    );
  }
}

class _InactiveHeaderRow extends StatelessWidget {
  const _InactiveHeaderRow({required this.title, required this.selection});

  final String title;
  final SelectableItems<Object?> selection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compactStyle = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
    );

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        TextButton.icon(
          style: compactStyle,
          onPressed: selection.totalCount > 0
              ? selection.enterSelectionMode
              : null,
          icon: const Icon(Icons.checklist_rounded, size: 18),
          label: Text(t.learn.main.stats.selection.selectAction),
        ),
      ],
    );
  }
}

class _ActiveHeaderRow extends StatelessWidget {
  const _ActiveHeaderRow({
    required this.selection,
    required this.onDeletePressed,
  });

  final SelectableItems<Object?> selection;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final coverageAction = StatsSelectionUiMapper.coverageAction(
      selection.coverage,
    );
    final compactStyle = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
    );
    final deleteStyle = compactStyle.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.onSurface.withValues(alpha: 0.38);
        }
        return colorScheme.error;
      }),
    );

    return Row(
      children: [
        TextButton.icon(
          style: compactStyle,
          onPressed: selection.exitSelectionMode,
          icon: const Icon(Icons.close_rounded, size: 18),
          label: Text(t.common.actions.cancel),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                TextButton.icon(
                  style: compactStyle,
                  onPressed: selection.totalCount > 0
                      ? selection.toggleSelectAll
                      : null,
                  icon: Icon(coverageAction.icon, size: 18),
                  label: Text(coverageAction.label),
                ),
                TextButton.icon(
                  style: deleteStyle,
                  onPressed: selection.selectedCount > 0
                      ? onDeletePressed
                      : null,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(t.common.actions.delete),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
