import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

class StatsSelectionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const StatsSelectionAppBar({
    super.key,
    required this.title,
    required this.selection,
    required this.showActions,
    required this.onDeletePressed,
  });

  final String title;
  final SelectableItems<Object?> selection;
  final bool showActions;
  final VoidCallback onDeletePressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: selection,
      builder: (context, _) => switch (selection.mode) {
        SelectionMode.inactive => _InactiveStatsAppBar(
          title: title,
          selection: selection,
          showActions: showActions,
        ),
        SelectionMode.active => _ActiveStatsAppBar(
          selection: selection,
          onDeletePressed: onDeletePressed,
        ),
      },
    );
  }
}

class _InactiveStatsAppBar extends StatelessWidget {
  const _InactiveStatsAppBar({
    required this.title,
    required this.selection,
    required this.showActions,
  });

  final String title;
  final SelectableItems<Object?> selection;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasItems = selection.totalCount > 0;

    return AppBar(
      title: Text(title),
      actions: [
        if (showActions)
          IconButton(
            onPressed: hasItems ? selection.enterSelectionMode : null,
            icon: const Icon(Icons.delete_outline),
            color: hasItems ? colorScheme.error : null,
            tooltip: t.common.selection.tooltips.deleteInactive,
          ),
      ],
    );
  }
}

class _ActiveStatsAppBar extends StatelessWidget {
  const _ActiveStatsAppBar({
    required this.selection,
    required this.onDeletePressed,
  });

  final SelectableItems<Object?> selection;
  final VoidCallback onDeletePressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final count = selection.selectedCount;
    final total = selection.totalCount;
    final coverageAction = StatsSelectionUiMapper.coverageAction(
      selection.coverage,
    );
    final canDelete = count > 0;

    return AppBar(
      leading: IconButton(
        onPressed: selection.exitSelectionMode,
        icon: const Icon(Icons.close_outlined),
        tooltip: t.common.selection.tooltips.close,
      ),
      title: Text(
        t.common.selection.status.selected(count: count, total: total),
      ),
      actions: [
        IconButton(
          icon: Icon(coverageAction.icon),
          tooltip: coverageAction.tooltip,
          onPressed: total > 0 ? selection.toggleSelectAll : null,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: t.common.selection.tooltips.deleteActive,
          onPressed: canDelete ? onDeletePressed : null,
          color: canDelete ? colorScheme.error : null,
        ),
      ],
    );
  }
}
