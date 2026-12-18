import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/playful_mode_card.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

enum AddGroupMethod { scan, create }

/// Chooser screen shown from the Docs tab FAB: scan pages into a new group,
/// or create an empty group to populate later.
class AddGroupScreen extends StatelessWidget {
  const AddGroupScreen({super.key, required this.onSelect});

  final ValueChanged<AddGroupMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    final strings = t.docs.add;
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(title: Text(strings.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppPadding.all),
        children: [
          Text(strings.subtitle, style: headerStyle),
          const SizedBox(height: AppSpacing.lg),
          for (final method in AddGroupMethod.values) ...[
            _AddGroupMethodCard(
              method: method,
              onTap: () => onSelect(method),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _AddGroupMethodCard extends StatelessWidget {
  const _AddGroupMethodCard({required this.method, required this.onTap});

  final AddGroupMethod method;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = t.docs.add.methods;
    final colorScheme = Theme.of(context).colorScheme;

    final (title, subtitle, icon) = switch (method) {
      AddGroupMethod.scan => (
        strings.scan.title,
        strings.scan.subtitle,
        Icons.document_scanner_outlined,
      ),
      AddGroupMethod.create => (
        strings.create.title,
        strings.create.subtitle,
        Icons.create_new_folder_outlined,
      ),
    };

    final (background, foreground, border) = switch (method) {
      AddGroupMethod.scan => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        colorScheme.primary,
      ),
      AddGroupMethod.create => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        colorScheme.secondary,
      ),
    };

    return PlayfulModeCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      backgroundColor: background,
      foregroundColor: foreground,
      borderColor: border,
      onTap: onTap,
    );
  }
}
