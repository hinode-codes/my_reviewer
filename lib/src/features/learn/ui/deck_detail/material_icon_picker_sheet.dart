import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/material_icon_catalog.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class MaterialIconPickerSheet extends StatefulWidget {
  const MaterialIconPickerSheet({super.key, this.selectedIconKey});

  final String? selectedIconKey;

  static Future<String?> show(BuildContext context, {String? selectedIconKey}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MaterialIconPickerSheet(selectedIconKey: selectedIconKey),
    );
  }

  @override
  State<MaterialIconPickerSheet> createState() =>
      _MaterialIconPickerSheetState();
}

class _MaterialIconPickerSheetState extends State<MaterialIconPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  QuizIconCategory _selectedCategory = QuizIconCategory.all;
  String _query = '';

  List<QuizIconEntry> get _filteredEntries {
    final q = _query.trim().toLowerCase();
    return MaterialIconCatalog.entries
        .where((entry) {
          final matchesCategory =
              _selectedCategory == QuizIconCategory.all ||
              entry.category == _selectedCategory;
          if (!matchesCategory) return false;
          if (q.isEmpty) return true;
          return entry.label.toLowerCase().contains(q) ||
              entry.key.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = t.learn.deckDetail.cover;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = _filteredEntries;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppPadding.all),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(strings.iconPickerTitle, style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: strings.searchIconsHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppPadding.all,
                  ),
                  itemCount: QuizIconCategory.values.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final category = QuizIconCategory.values[index];
                    return FilterChip(
                      selected: _selectedCategory == category,
                      showCheckmark: false,
                      label: Text(_categoryLabel(category)),
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          strings.noIconsFound,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : GridView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(AppPadding.all),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 88,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 0.88,
                            ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final entry = items[index];
                          final isSelected =
                              entry.key == widget.selectedIconKey;

                          return _IconGridTile(
                            entry: entry,
                            isSelected: isSelected,
                            onTap: () => Navigator.of(context).pop(entry.key),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _categoryLabel(QuizIconCategory category) {
    final labels = t.learn.deckDetail.cover.categories;
    return switch (category) {
      QuizIconCategory.all => labels.all,
      QuizIconCategory.study => labels.study,
      QuizIconCategory.science => labels.science,
      QuizIconCategory.math => labels.math,
      QuizIconCategory.biology => labels.biology,
      QuizIconCategory.tech => labels.tech,
      QuizIconCategory.humanities => labels.humanities,
      QuizIconCategory.business => labels.business,
      QuizIconCategory.arts => labels.arts,
    };
  }
}

class _IconGridTile extends StatelessWidget {
  const _IconGridTile({
    required this.entry,
    required this.isSelected,
    required this.onTap,
  });

  final QuizIconEntry entry;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary.withValues(alpha: 0.14)
                      : colorScheme.secondaryContainer.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  entry.icon,
                  size: 22,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.label,
                style: textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
