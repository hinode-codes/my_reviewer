import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/material_icon_catalog.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class DeckProfileRow extends StatelessWidget {
  const DeckProfileRow({super.key, required this.deck});

  final QuizDeck deck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        _DeckAvatar(cover: deck.cover),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            deck.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DeckAvatar extends StatelessWidget {
  const _DeckAvatar({required this.cover});

  final DeckCover? cover;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeCover = cover;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primaryContainer,
      ),
      clipBehavior: Clip.antiAlias,
      child: switch (activeCover?.kind) {
        DeckCoverKind.image => Image.file(
          File(activeCover!.reference),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              _FallbackIcon(color: colorScheme.onPrimaryContainer),
        ),
        DeckCoverKind.icon => Icon(
          MaterialIconCatalog.resolve(activeCover!.reference),
          color: colorScheme.onPrimaryContainer,
        ),
        null => _FallbackIcon(color: colorScheme.onPrimaryContainer),
      },
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(child: Icon(Icons.style_rounded, size: 16, color: color));
  }
}
