import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:provider/provider.dart';

import 'transcription_empty_view.dart';
import 'transcription_metadata_bar.dart';
import 'transcription_queued_view.dart';
import 'transcription_running_view.dart';
import 'transcription_succeeded_view.dart';
import 'transcription_terminal_view.dart';

class PageTranscriptionBody extends StatelessWidget {
  const PageTranscriptionBody({super.key, required this.docId});

  final String docId;

  @override
  Widget build(BuildContext context) {
    final isFullScreen = context.select<FullScreenController, bool>(
      (c) => c.isFullScreen,
    );
    final state = context
        .select<PageViewerTranscriptionController, PageTranscriptionState>(
          (c) => c.stateFor(docId),
        );
    final isReadingMode = isFullScreen && state is PageTranscriptionSucceeded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isReadingMode) TranscriptionMetadataBar(state: state),

        Expanded(
          child: AnimatedSwitcher(
            duration: AppDurations.medium,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: KeyedSubtree(
              key: ValueKey(state.runtimeType),
              child: switch (state) {
                PageTranscriptionLoading() => const TranscriptionLoadingView(),
                PageTranscriptionLoadFailed() => TranscriptionLoadFailedView(
                  error: state.error,
                  onRetry: () => context
                      .read<PageViewerTranscriptionController>()
                      .retryLoad(),
                ),
                PageTranscriptionNone() => TranscriptionNoneView(docId: docId),
                PageTranscriptionQueued() => TranscriptionQueuedView(
                  state: state,
                  docId: docId,
                ),
                PageTranscriptionResumed() => TranscriptionResumedView(
                  state: state,
                  docId: docId,
                ),
                PageTranscriptionRetrying() => TranscriptionRetryingView(
                  state: state,
                  docId: docId,
                ),
                PageTranscriptionRunning() => TranscriptionRunningView(
                  state: state,
                  docId: docId,
                ),
                PageTranscriptionSucceeded() => TranscriptionSucceededView(
                  docId: docId,
                  state: state,
                ),
                PageTranscriptionCancelled() => TranscriptionCancelledView(
                  docId: docId,
                  state: state,
                ),
                PageTranscriptionDead() => TranscriptionDeadView(
                  docId: docId,
                  state: state,
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}
