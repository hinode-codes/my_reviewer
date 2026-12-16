import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/ui/deck_edit/deck_profile_row.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class RemoveFromDecksSheet extends StatefulWidget {
  const RemoveFromDecksSheet({super.key, required this.owningDecks});

  final List<({QuizDeck deck, int questionCount})> owningDecks;

  static Future<List<String>?> show(
    BuildContext context, {
    required List<({QuizDeck deck, int questionCount})> owningDecks,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => RemoveFromDecksSheet(owningDecks: owningDecks),
    );
  }

  @override
  State<RemoveFromDecksSheet> createState() => _RemoveFromDecksSheetState();
}

class _RemoveFromDecksSheetState extends State<RemoveFromDecksSheet> {
  final Set<String> _selectedDeckIds = {};

  void _toggleDeck(String deckId) {
    setState(() {
      if (!_selectedDeckIds.remove(deckId)) {
        _selectedDeckIds.add(deckId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final copy = t.learn.questionBank.removeFromDecksSheet;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              copy.subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: widget.owningDecks.length,
                itemBuilder: (context, index) {
                  final entry = widget.owningDecks[index];
                  final isAtMinimum =
                      entry.questionCount <=
                      DeckEditController.minQuestionsRequired;
                  final isSelected = _selectedDeckIds.contains(entry.deck.id);
                  final isLast = index == widget.owningDecks.length - 1;

                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                    child: Material(
                      color: isSelected
                          ? colorScheme.primaryContainer
                          : colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: isAtMinimum
                            ? null
                            : () => _toggleDeck(entry.deck.id),
                        child: Opacity(
                          opacity: isAtMinimum ? 0.5 : 1.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: DeckProfileRow(deck: entry.deck),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t.learn.main.decks.questionCount(
                                    n: entry.questionCount,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Checkbox(
                                  value: isSelected,
                                  onChanged: isAtMinimum
                                      ? null
                                      : (_) => _toggleDeck(entry.deck.id),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(t.common.actions.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _selectedDeckIds.isEmpty
                        ? null
                        : () =>
                              Navigator.of(context)
                                  .pop(_selectedDeckIds.toList()),
                    child: Text(copy.confirm),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
