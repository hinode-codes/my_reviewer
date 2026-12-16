import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_source_picker_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:provider/provider.dart';

class GroupPageGrid extends StatelessWidget {
  const GroupPageGrid({
    super.key,
    required this.group,
    required this.isWholeGroupSelected,
  });

  static const int _maxVisibleRows = 3;
  static const double _maxTileWidth = 84;
  static const double _thumbnailAspectRatio = 3 / 4;
  static const double _labelAreaHeight = 28;

  final SelectableGroupItem group;
  final bool isWholeGroupSelected;

  @override
  Widget build(BuildContext context) {
    final selectedDocIds = context
        .select<QuizSourcePickerController, Set<String>>(
          (c) => c.selectedDocIds,
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppSpacing.sm;
        final availableWidth = constraints.maxWidth;
        final crossAxisCount = math.max(
          1,
          (availableWidth / (_maxTileWidth + spacing)).ceil(),
        );
        final usableWidth = math.max(
          0.0,
          availableWidth - spacing * (crossAxisCount - 1),
        );
        final tileWidth = usableWidth / crossAxisCount;
        final tileHeight =
            (tileWidth / _thumbnailAspectRatio) + _labelAreaHeight;

        final totalRows = (group.pages.length / crossAxisCount).ceil();
        final visibleRows = math.min(totalRows, _maxVisibleRows);
        final gridHeight =
            visibleRows * tileHeight + math.max(0, visibleRows - 1) * spacing;

        return SizedBox(
          height: gridHeight,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
              mainAxisExtent: tileHeight,
            ),
            itemCount: group.pages.length,
            itemBuilder: (context, index) {
              final page = group.pages[index];
              return PageThumbnailChip(
                page: page,
                pageNumber: index + 1,
                isSelected:
                    isWholeGroupSelected || selectedDocIds.contains(page.docId),
                onTap: () => context
                    .read<QuizSourcePickerController>()
                    .togglePage(group, page.docId),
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
