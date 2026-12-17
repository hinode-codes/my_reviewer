import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_group_item.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_document_source_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:provider/provider.dart';

class GroupPageGrid extends StatefulWidget {
  const GroupPageGrid({
    super.key,
    required this.group,
    required this.isWholeGroupSelected,
  });

  static const double _maxTileWidth = 84;
  static const double _thumbnailAspectRatio = 3 / 4;
  static const double _labelAreaHeight = 28;
  static const double _gridPadding = 8;

  final SelectableGroupItem group;
  final bool isWholeGroupSelected;

  @override
  State<GroupPageGrid> createState() => _GroupPageGridState();
}

class _GroupPageGridState extends State<GroupPageGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedDocIds = context
        .select<QuizDocumentSourceController, Set<String>>(
          (c) => c.selectedDocIds,
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.sm;
        const padding = GroupPageGrid._gridPadding;
        final innerWidth = math.max(0.0, constraints.maxWidth - padding * 2);
        final crossAxisCount = math.max(
          1,
          (innerWidth / (GroupPageGrid._maxTileWidth + spacing)).ceil(),
        );
        final usableWidth = math.max(
          0.0,
          innerWidth - spacing * (crossAxisCount - 1),
        );
        final tileWidth = usableWidth / crossAxisCount;
        final tileHeight =
            (tileWidth / GroupPageGrid._thumbnailAspectRatio) +
            GroupPageGrid._labelAreaHeight;

        return Scrollbar(
          controller: _scrollController,
          child: GridView.builder(
            controller: _scrollController,
            primary: false,
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(padding),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              mainAxisExtent: tileHeight,
            ),
            itemCount: widget.group.pages.length,
            itemBuilder: (context, index) {
              final page = widget.group.pages[index];
              return PageThumbnailChip(
                page: page,
                pageNumber: index + 1,
                isSelected:
                    widget.isWholeGroupSelected ||
                    selectedDocIds.contains(page.docId),
                onTap: () => context
                    .read<QuizDocumentSourceController>()
                    .togglePage(widget.group, page.docId),
              );
            },
          ),
        );
      },
    );
  }
}

class PageThumbnailChip extends StatelessWidget {
  const PageThumbnailChip({
    super.key,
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(page.thumbnailAbsolutePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.description_outlined),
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
                          size: 16,
                          color: colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              child: Text(
                'P.$pageNumber',
                style: Theme.of(context).textTheme.labelSmall,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
