import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_detail_controller.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

enum _DeckDetailAction { edit, addMoreQuestions, delete }

class DeckDetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DeckDetailAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final deckName = context.select<DeckDetailController, String?>(
      (c) => c.deck?.name,
    );

    return AppBar(
      title: Text(deckName ?? t.learn.main.title),
      actions: [
        IconButton(
          tooltip: t.learn.main.stats.title,
          icon: const Icon(Icons.bar_chart_outlined),
          onPressed: () => LearnDeckStatsRouteData(
            deckId: context.read<DeckDetailController>().deckId,
          ).push(context),
        ),
        PopupMenuButton<_DeckDetailAction>(
          onSelected: (action) => unawaited(_handleAction(context, action)),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: _DeckDetailAction.edit,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 8),
                  Text(t.learn.main.decks.actions.edit),
                ],
              ),
            ),
            PopupMenuItem(
              value: _DeckDetailAction.addMoreQuestions,
              child: Row(
                children: [
                  Icon(Icons.add_outlined),
                  SizedBox(width: 8),
                  Text(t.learn.main.decks.actions.generateMore),
                ],
              ),
            ),
            PopupMenuItem(
              value: _DeckDetailAction.delete,
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  SizedBox(width: 8),
                  Text(t.common.actions.delete),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    _DeckDetailAction action,
  ) async {
    final controller = context.read<DeckDetailController>();

    switch (action) {
      case _DeckDetailAction.edit:
        await LearnDeckEditRouteData(deckId: controller.deckId).push(context);
        if (!context.mounted) {
          return;
        }
        controller.reload();
      case _DeckDetailAction.addMoreQuestions:
        await LearnCreateMethodsRouteData(target: controller.deckId)
            .push(context);
        if (!context.mounted) {
          return;
        }
        controller.reload();
      case _DeckDetailAction.delete:
        final deckName = controller.deck?.name ?? '';
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(t.learn.main.decks.deleteDialog.title),
            content: Text(
              t.learn.main.decks.deleteDialog.message(name: deckName),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(t.common.actions.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(t.common.actions.delete),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await controller.deleteDeck();
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
    }
  }
}
