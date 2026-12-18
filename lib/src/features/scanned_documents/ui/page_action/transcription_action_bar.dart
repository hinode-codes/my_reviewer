import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_bar.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/share_transcription_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/view_image_action.dart';

import 'delete_page_action.dart';
import 'page_more_menu_action.dart';

/// The transcription viewer's bottom actions: share, delete, back to the image,
/// and more. The screen hides it in reading mode.
class TranscriptionActionBar extends StatelessWidget {
  const TranscriptionActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageActionBar(
      actions: [
        ShareTranscriptionAction(),
        DeletePageAction(),
        ViewImageAction(),
        PageMoreMenuAction(),
      ],
    );
  }
}
