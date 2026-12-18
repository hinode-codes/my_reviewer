import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:provider/provider.dart';

extension CurrentTranscription on BuildContext {
  /// The live transcription state of the page on screen, or null while the
  /// page itself has not loaded yet. Only call it from build.
  PageTranscriptionState? watchCurrentTranscriptionState() {
    final docId = select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );

    return select<PageViewerTranscriptionController, PageTranscriptionState?>(
      (c) => docId == null ? null : c.stateFor(docId),
    );
  }

  /// The finished transcription of the page on screen, or null while that
  /// page is loading, queued, running or failed. Only call it from build.
  PageTranscriptionSucceeded? watchCurrentSucceededTranscription() {
    final state = watchCurrentTranscriptionState();
    return state is PageTranscriptionSucceeded ? state : null;
  }

  /// The transcription metadata row of the page on screen, if one exists.
  /// Only call it from build.
  ScannedDocumentTranscriptionModel? watchCurrentTranscriptionRow() {
    final docId = select<PageViewerController, String?>(
      (c) => c.docAt(c.currentIndex)?.id,
    );

    return select<
      PageViewerTranscriptionController,
      ScannedDocumentTranscriptionModel?
    >((c) {
      if (docId == null) {
        return null;
      }
      // Depend on metadataRevision so updates to the row (e.g. ext) rebuild.
      c.metadataRevision;
      return c.transcriptionFor(docId);
    });
  }
}

extension PageTranscriptionStateActions on PageTranscriptionState {
  /// True when the user can start or retry transcription from the menu.
  /// False while loading, on lookup failure, or while a job is already active.
  bool get canTranscribe => switch (this) {
    PageTranscriptionNone() ||
    PageTranscriptionCancelled() ||
    PageTranscriptionDead() ||
    PageTranscriptionSucceeded() => true,
    PageTranscriptionLoading() ||
    PageTranscriptionLoadFailed() ||
    PageTranscriptionQueued() ||
    PageTranscriptionResumed() ||
    PageTranscriptionRetrying() ||
    PageTranscriptionRunning() => false,
  };
}
