import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_creation_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_create_method.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/playful_mode_card.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
// ASSUMED PATH: adjust to wherever PlayfulModeCard lives in your project.
import 'package:provider/provider.dart';

/// Step 2: pick how the deck gets its questions. One fun button per method.
class QuizCreateMethodsScreen extends StatelessWidget {
  const QuizCreateMethodsScreen({super.key, required this.onSelect});

  final ValueChanged<QuizCreateMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    final isAppending = context.select<QuizCreationSessionController, bool>(
      (c) => c.isAppending,
    );
    final deckName = context.select<QuizCreationSessionController, String>(
      (c) => c.deckName,
    );
    final picker = t.learn.sourcePicker;
    final methods = t.learn.create.methods;
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isAppending ? methods.appendTitle : methods.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppPadding.all),
        children: [
          if (isAppending)
            Text(picker.appendDisclaimer, style: headerStyle)
          else ...[
            Text(deckName, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(picker.subtitle, style: headerStyle),
          ],
          const SizedBox(height: AppSpacing.lg),
          for (final method in QuizCreateMethod.values) ...[
            _MethodCard(method: method, onTap: () => onSelect(method)),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.method, required this.onTap});

  final QuizCreateMethod method;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = t.learn.create.methods;
    final colorScheme = Theme.of(context).colorScheme;

    final (title, subtitle, icon) = switch (method) {
      QuizCreateMethod.scanAndGenerate => (
        strings.scanGenerate.title,
        strings.scanGenerate.subtitle,
        Icons.document_scanner_outlined,
      ),
      QuizCreateMethod.generateFromDocuments => (
        strings.generateDocuments.title,
        strings.generateDocuments.subtitle,
        Icons.description_outlined,
      ),
      QuizCreateMethod.generateFromNotes => (
        strings.generateNotes.title,
        strings.generateNotes.subtitle,
        Icons.notes_outlined,
      ),
      QuizCreateMethod.importJson => (
        strings.importJson.title,
        strings.importJson.subtitle,
        Icons.file_upload_outlined,
      ),
      QuizCreateMethod.selectExisting => (
        strings.selectExisting.title,
        strings.selectExisting.subtitle,
        Icons.checklist_outlined,
      ),
    };

    final (background, foreground, border) = switch (method) {
      QuizCreateMethod.scanAndGenerate => (
        colorScheme.primary,
        colorScheme.onPrimary,
        colorScheme.primary,
      ),
      QuizCreateMethod.generateFromDocuments => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        colorScheme.primary,
      ),
      QuizCreateMethod.generateFromNotes => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        colorScheme.secondary,
      ),
      QuizCreateMethod.importJson => (
        colorScheme.tertiaryContainer,
        colorScheme.onTertiaryContainer,
        colorScheme.tertiary,
      ),
      QuizCreateMethod.selectExisting => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurface,
        colorScheme.outline,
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
