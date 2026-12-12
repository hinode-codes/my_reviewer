import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';

enum ChromeVisibility {
  shown,
  hidden;

  ChromeVisibility get toggled => switch (this) {
    ChromeVisibility.shown => ChromeVisibility.hidden,
    ChromeVisibility.hidden => ChromeVisibility.shown,
  };
}

/// Fades [child] in and out without changing layout. While hidden it ignores
/// taps and is removed from the semantics tree, so screen readers can't focus
/// an invisible control.
class FadingChrome extends StatelessWidget {
  const FadingChrome({
    super.key,
    required this.visibility,
    required this.child,
  });

  final ChromeVisibility visibility;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isHidden = visibility == ChromeVisibility.hidden;

    return ExcludeSemantics(
      excluding: isHidden,
      child: IgnorePointer(
        ignoring: isHidden,
        child: AnimatedOpacity(
          opacity: isHidden ? 0 : 1,
          duration: AppDurations.medium,
          curve: Curves.easeInOut,
          child: child,
        ),
      ),
    );
  }
}

/// [FadingChrome] for `Scaffold.appBar`, which needs a [PreferredSizeWidget].
class FadingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FadingAppBar({
    super.key,
    required this.visibility,
    required this.child,
  });

  final ChromeVisibility visibility;
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => child.preferredSize;

  @override
  Widget build(BuildContext context) {
    return FadingChrome(visibility: visibility, child: child);
  }
}
