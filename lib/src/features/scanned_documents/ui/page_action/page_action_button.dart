import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

/// One icon-over-label action of a [PageActionBar], like the row at the
/// bottom of a phone gallery. A null [onPressed] dims it instead of hiding
/// it, so the bar never reflows while a page loads or transcribes.
///
/// Takes its colour from the surrounding [IconTheme], which the bar sets, so
/// the same button works on the themed and the scrim-backed bar.
class PageActionButton extends StatelessWidget {
  const PageActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base =
        IconTheme.of(context).color ?? theme.colorScheme.onSurfaceVariant;
    final color = onPressed == null
        ? base.withValues(alpha: DocsUiConstants.pageActionDisabledOpacity)
        : base;

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
