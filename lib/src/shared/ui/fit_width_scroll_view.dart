// shared/ui/fit_width_scroll_view.dart
import 'package:material_ui/material_ui.dart';

/// Lays [child] out at the full width and its own natural height, and
/// scrolls vertically when that is taller than the space available.
///
/// [child] must size itself from its width (an AspectRatio does). When it is
/// shorter than the space it is centred and nothing scrolls. [scrollKey]
/// should be a [PageStorageKey] when the offset must survive rebuilds.
class FitWidthScrollView extends StatelessWidget {
  const FitWidthScrollView({super.key, required this.child, this.scrollKey});

  final Widget child;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: scrollKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}
