import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:provider/provider.dart';

class FullScreenScope extends StatefulWidget {
  const FullScreenScope({
    super.key,
    required this.child,
    this.isAllowed = true,
  });

  final bool isAllowed;
  final Widget child;

  @override
  State<FullScreenScope> createState() => _FullScreenScopeState();
}

class _FullScreenScopeState extends State<FullScreenScope> {
  late final FullScreenController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<FullScreenController>();
    _enforceGuard();
  }

  @override
  void didUpdateWidget(covariant FullScreenScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isAllowed != widget.isAllowed) {
      _enforceGuard();
    }
  }

  void _enforceGuard() {
    if (!widget.isAllowed && _controller.isFullScreen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.isAllowed) {
          _controller.exit();
        }
      });
    }
  }

  @override
  void dispose() {
    if (_controller.isFullScreen) {
      // Reset system UI without triggering synchronous rebuilds during teardown
      _controller.resetSilently();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFullScreen = context.select<FullScreenController, bool>(
      (c) => c.isFullScreen,
    );

    return PopScope(
      canPop: !isFullScreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isFullScreen) {
          _controller.exit();
        }
      },
      child: widget.child,
    );
  }
}
