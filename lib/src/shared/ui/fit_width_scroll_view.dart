// ui/viewer/transcription/components/fit_width_scroll_view.dart
import 'package:material_ui/material_ui.dart';

/// Sizes [child] to the full width at [aspectRatio]. If that is taller than
/// the space available it scrolls vertically; otherwise it is centred, so
/// short pages look exactly as they did before.
///
/// [scrollKey] should be a [PageStorageKey] when the scroll offset must
/// survive the route being rebuilt (the viewer's PageStorage bucket does the
/// saving).
class FitWidthScrollView extends StatelessWidget {
  const FitWidthScrollView({
    super.key,
    required this.aspectRatio,
    required this.minFillFraction,
    required this.child,
    this.scrollKey,
  });

  final double aspectRatio;

  /// Smallest share of the available width the page may shrink to so that the
  /// whole page still fits without scrolling. Below it the page fills the
  /// width and scrolls instead.
  final double minFillFraction;
  final Widget child;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Width of the page if it were sized to fit the height.
        final fittedWidth = constraints.maxHeight * aspectRatio;

        if (fittedWidth >= constraints.maxWidth * minFillFraction) {
          // Whole page fits, at full width or only slightly narrower.
          return Center(child: child);
        }

        return SingleChildScrollView(key: scrollKey, child: child);
      },
    );
  }
}
