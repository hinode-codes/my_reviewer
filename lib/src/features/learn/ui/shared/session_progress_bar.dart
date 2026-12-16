import 'package:material_ui/material_ui.dart';

class SessionProgressBar extends StatelessWidget {
  const SessionProgressBar({super.key, required this.progress});

  final double progress;

  static const Duration _animDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: colorScheme.surfaceContainerHighest),
            AnimatedFractionallySizedBox(
              duration: _animDuration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
