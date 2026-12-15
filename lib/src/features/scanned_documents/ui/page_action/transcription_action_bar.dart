import 'package:material_ui/material_ui.dart';

import 'move_page_action.dart';
import 'page_action_bar.dart';
import 'share_transcription_action.dart';
import 'transcribe_again_action.dart';
import 'view_image_action.dart';

/// The transcription viewer's bottom actions: share, move, back to the
/// image, transcribe again. The screen hides it in reading mode.
class TranscriptionActionBar extends StatelessWidget {
  const TranscriptionActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageActionBar(
      actions: [
        ShareTranscriptionAction(),
        MovePageAction(),
        ViewImageAction(),
        TranscribeAgainAction(),
      ],
    );
  }
}
