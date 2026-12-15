import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:provider/provider.dart';

extension CurrentTranscription on BuildContext {
  /// The finished transcription of the page on screen, or null while that
  /// page is loading, queued, running or failed. Only call it from build.
  PageTranscriptionSucceeded? watchCurrentSucceededTranscription() {
    final docId = select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );

    return select<
      PageViewerTranscriptionController,
      PageTranscriptionSucceeded?
    >((c) {
      if (docId == null) {
        return null;
      }

      final state = c.stateFor(docId);
      return state is PageTranscriptionSucceeded ? state : null;
    });
  }
}
