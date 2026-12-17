import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_group_item.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_document_source_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_create/group_page_grid.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class GroupSelectionCard extends StatelessWidget {
  const GroupSelectionCard({super.key, required this.group});

  static const double _expandedBodyMaxHeight = 220;

  final SelectableGroupItem group;

  @override
  Widget build(BuildContext context) {
    final isWholeGroupSelected = context
        .select<QuizDocumentSourceController, bool>(
          (c) => c.selectedGroupId == group.groupId,
        );
    final selectedPagesInGroup = context
        .select<QuizDocumentSourceController, int>((c) {
          if (c.selectedGroupId == group.groupId) return group.pageCount;
          return group.pages
              .where((p) => c.selectedDocIds.contains(p.docId))
              .length;
        });
    final isExpanded = context.select<QuizDocumentSourceController, bool>(
      (c) => c.expandedGroupIds.contains(group.groupId),
    );

    final hasAnySelection = selectedPagesInGroup > 0;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: hasAnySelection
          ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: hasAnySelection
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: hasAnySelection ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => context
                .read<QuizDocumentSourceController>()
                .toggleWholeGroup(group.groupId),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  Checkbox(
                    value: isWholeGroupSelected
                        ? true
                        : (selectedPagesInGroup > 0 ? null : false),
                    tristate: true,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (_) => context
                        .read<QuizDocumentSourceController>()
                        .toggleWholeGroup(group.groupId),
                  ),
                  const SizedBox(width: AppSpacing.xs),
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
                          .read<QuizDocumentSourceController>()
                          .toggleExpandedGroup(group.groupId),
                    ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: _expandedBodyMaxHeight,
              ),
              child: GroupPageGrid(
                group: group,
                isWholeGroupSelected: isWholeGroupSelected,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
