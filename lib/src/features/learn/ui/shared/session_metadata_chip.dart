import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

class SessionMetadataChip extends StatelessWidget {
  const SessionMetadataChip({
    super.key,
    required this.icon,
    this.label,
    this.child,
    this.highlighted = false,
  }) : assert(label != null || child != null);

  final Widget icon;
  final String? label;
  final Widget? child;
  final bool highlighted;

  static const Duration _animDuration = Duration(milliseconds: 240);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: _animDuration,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 2,
          color: highlighted
              ? colorScheme.tertiary
              : colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: AppSpacing.sm),
          child ??
              Text(
                label!,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: highlighted
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onSurface,
                ),
              ),
        ],
      ),
    );
  }
}
