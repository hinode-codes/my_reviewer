import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_detail_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_detail/material_icon_picker_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/widgets/deck_cover_avatar.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

enum _CoverEditAction { chooseIcon, chooseImage, remove }

class DeckHeroCard extends StatelessWidget {
  const DeckHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = context.select<DeckDetailController, QuizDeck?>((c) => c.deck);
    final questionCount = context.select<DeckDetailController, int?>(
      (c) => c.questionCount,
    );
    final isUpdatingCover = context.select<DeckDetailController, bool>(
      (c) => c.isUpdatingCover,
    );
    final cover = context.select<DeckDetailController, DeckCover?>(
      (c) => c.deck?.cover,
    );

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              DeckCoverAvatar(
                cover: cover,
                size: 132,
                onEditTap: () => unawaited(_onEditCover(context)),
              ),
              if (isUpdatingCover)
                const SizedBox(
                  width: 132,
                  height: 132,
                  child: CircularProgressIndicator.adaptive(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            deck?.name ?? '',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (deck?.description != null && deck!.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              deck.description!,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (questionCount != null) ...[
            const SizedBox(height: 6),
            Text(
              t.learn.main.decks.questionCount(n: questionCount),
              style: textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _onEditCover(BuildContext context) async {
    final controller = context.read<DeckDetailController>();
    if (controller.isUpdatingCover) return;

    final coverStrings = t.learn.deckDetail.cover;
    final currentCover = controller.deck?.cover;

    final choice = await showModalBottomSheet<_CoverEditAction>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.emoji_symbols_rounded),
              title: Text(coverStrings.chooseIcon),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_CoverEditAction.chooseIcon),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(coverStrings.chooseImage),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_CoverEditAction.chooseImage),
            ),
            if (currentCover != null)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(sheetContext).colorScheme.error,
                ),
                title: Text(
                  coverStrings.removeImage,
                  style: TextStyle(
                    color: Theme.of(sheetContext).colorScheme.error,
                  ),
                ),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_CoverEditAction.remove),
              ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;

    switch (choice) {
      case _CoverEditAction.chooseIcon:
        final selectedIcon = await MaterialIconPickerSheet.show(
          context,
          selectedIconKey: currentCover?.kind == DeckCoverKind.icon
              ? currentCover!.reference
              : null,
        );
        if (selectedIcon != null) {
          await controller.saveCoverIcon(selectedIcon);
        }
      case _CoverEditAction.chooseImage:
        final picked = await FilePicker.pickFile(type: FileType.image);
        if (picked != null) {
          await controller.saveCoverFromFile(picked);
        }
      case _CoverEditAction.remove:
        await controller.removeCover();
      case null:
        break;
    }
  }
}
