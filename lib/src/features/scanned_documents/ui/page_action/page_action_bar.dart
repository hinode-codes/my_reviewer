import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

/// Evenly spaced [actions] along the bottom of a page viewer, clear of the
/// system gesture bar. Shared by the image and transcription viewers; each
/// passes only the actions that make sense for it.
///
/// Colours default to the theme. The image viewer passes scrim colours so the
/// bar matches its translucent app bar.
class PageActionBar extends StatelessWidget {
  const PageActionBar({
    super.key,
    required this.actions,
    this.backgroundColor,
    this.foregroundColor,
  });

  final List<Widget> actions;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: backgroundColor ?? scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: IconTheme(
            data: IconThemeData(
              color: foregroundColor ?? scheme.onSurfaceVariant,
            ),
            child: SizedBox(
              height: DocsUiConstants.pageActionBarHeight,
              child: Row(
                children: [
                  for (final action in actions) Expanded(child: action),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
