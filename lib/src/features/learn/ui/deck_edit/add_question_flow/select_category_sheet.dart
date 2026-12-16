import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class SelectCategorySheet extends StatelessWidget {
  const SelectCategorySheet({
    super.key,
    required this.categories,
    required this.onSelectCategory,
    required this.onCancel,
  });

  final List<({String? categoryId, String categoryName})> categories;
  final ValueChanged<({String? categoryId, String categoryName})>
  onSelectCategory;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = t.learn.deckEdit.addFlow;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.selectCategoryTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              copy.selectCategorySubtitle,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final item = categories[index];
                  final isLast = index == categories.length - 1;
                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                    child: Card.outlined(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(item.categoryName),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => onSelectCategory(item),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCancel,
              child: Text(t.common.actions.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
