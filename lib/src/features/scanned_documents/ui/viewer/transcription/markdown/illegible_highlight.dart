import 'package:material_ui/material_ui.dart';

const double _highlightRadius = 4;
const double _highlightHorizontalPadding = 4;
const double _highlightBackgroundAlpha = 0.5;

class IllegibleHighlight extends StatelessWidget {
  const IllegibleHighlight({
    super.key,
    required this.label,
    required this.style,
    this.onTap,
  });

  final String label;
  final TextStyle? style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(
          alpha: _highlightBackgroundAlpha,
        ),
        borderRadius: BorderRadius.circular(_highlightRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _highlightHorizontalPadding,
        ),
        child: Text(
          label,
          style: style?.copyWith(
            color: scheme.onErrorContainer,
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.wavy,
            decorationColor: scheme.error,
          ),
        ),
      ),
    );

    if (onTap == null) {
      return badge;
    }

    return GestureDetector(onTap: onTap, child: badge);
  }
}
