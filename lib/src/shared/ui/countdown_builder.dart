import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/controllers/countdown_controller.dart';

typedef CountdownWidgetBuilder = Widget Function(
  BuildContext context,
  Duration remaining,
);

/// Counts down from [duration] and rebuilds [builder] on every tick. It
/// knows nothing about what is being waited for; the caller decides how
/// [remaining] is shown.
///
/// The countdown restarts from [duration] whenever [restartKey] changes
/// (compared with `==`, so a record such as `(jobId, attempts)` works). A
/// change to [duration] alone does not restart it.
class CountdownBuilder extends StatefulWidget {
  const CountdownBuilder({
    super.key,
    required this.duration,
    required this.builder,
    this.restartKey,
  });

  final Duration duration;
  final Object? restartKey;
  final CountdownWidgetBuilder builder;

  @override
  State<CountdownBuilder> createState() => _CountdownBuilderState();
}

class _CountdownBuilderState extends State<CountdownBuilder> {
  late CountdownController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CountdownController(widget.duration);
  }

  @override
  void didUpdateWidget(CountdownBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.restartKey != widget.restartKey) {
      _controller.dispose();
      _controller = CountdownController(widget.duration);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => widget.builder(context, _controller.remaining),
    );
  }
}
