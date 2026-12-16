import 'package:emojis/emojis.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class FlashcardRatingBar extends StatelessWidget {
  const FlashcardRatingBar({
    super.key,
    required this.isEnabled,
    required this.isCurrentCardRetried,
    required this.intervalPreviews,
    required this.onRate,
  });

  final bool isEnabled;
  final bool isCurrentCardRetried;
  final Map<FlashcardRating, String> intervalPreviews;
  final ValueChanged<FlashcardRating> onRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final copy = t.learn.flashcards;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 24),
          Text(
            copy.rateSectionTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RatingButton(
                  emoji: Emojis.downcastFaceWithSweat,
                  ratingLabel: copy.ratings.again,
                  tooltipMessage: copy.ratingTooltips.again,
                  intervalLabel: isCurrentCardRetried
                      ? (intervalPreviews[FlashcardRating.again] ?? '')
                      : copy.ratings.now,
                  semanticContainerColor: colorScheme.errorContainer,
                  semanticForegroundColor: colorScheme.onErrorContainer,
                  onPressed: isEnabled
                      ? () => onRate(FlashcardRating.again)
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RatingButton(
                  emoji: Emojis.grinningFaceWithSweat,
                  ratingLabel: copy.ratings.hard,
                  tooltipMessage: copy.ratingTooltips.hard,
                  intervalLabel: intervalPreviews[FlashcardRating.hard] ?? '',
                  onPressed: isEnabled
                      ? () => onRate(FlashcardRating.hard)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _RatingButton(
                  emoji: Emojis.slightlySmilingFace,
                  ratingLabel: copy.ratings.good,
                  tooltipMessage: copy.ratingTooltips.good,
                  intervalLabel: intervalPreviews[FlashcardRating.good] ?? '',
                  outlineColor: colorScheme.primary,
                  onPressed: isEnabled
                      ? () => onRate(FlashcardRating.good)
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RatingButton(
                  emoji: Emojis.starStruck,
                  ratingLabel: copy.ratings.easy,
                  tooltipMessage: copy.ratingTooltips.easy,
                  intervalLabel: intervalPreviews[FlashcardRating.easy] ?? '',
                  semanticContainerColor: colorScheme.tertiaryContainer,
                  semanticForegroundColor: colorScheme.onTertiaryContainer,
                  onPressed: isEnabled
                      ? () => onRate(FlashcardRating.easy)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.emoji,
    required this.ratingLabel,
    required this.tooltipMessage,
    required this.intervalLabel,
    required this.onPressed,
    this.semanticContainerColor,
    this.semanticForegroundColor,
    this.outlineColor,
  });

  final String emoji;
  final String ratingLabel;
  final String tooltipMessage;
  final String intervalLabel;
  final VoidCallback? onPressed;
  final Color? semanticContainerColor;
  final Color? semanticForegroundColor;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null;

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Opacity(
              opacity: isEnabled ? 1.0 : 0.38,
              child: Text(emoji, style: theme.textTheme.titleMedium),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ratingLabel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            intervalLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Tooltip(
      message: tooltipMessage,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(0, 52),
          backgroundColor: semanticContainerColor,
          foregroundColor: semanticForegroundColor,
          side: isEnabled && outlineColor != null
              ? BorderSide(color: outlineColor!)
              : null,
        ),
        child: content,
      ),
    );
  }
}
