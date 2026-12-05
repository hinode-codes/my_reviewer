import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/transcription_ui_constants.dart';

/// Blinking block cursor shown while a transcription is still streaming.
class StreamingCursor extends StatefulWidget {
  const StreamingCursor({super.key, required this.height});

  final double height;

  @override
  State<StreamingCursor> createState() => _StreamingCursorState();
}

class _StreamingCursorState extends State<StreamingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: TranscriptionUiConstants.cursorBlinkDuration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: TranscriptionUiConstants.streamingCursorWidth,
        height: widget.height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(
            TranscriptionUiConstants.streamingCursorRadius,
          ),
        ),
      ),
    );
  }
}
