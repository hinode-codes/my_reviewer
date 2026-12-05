import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_app_bar.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/transcription_page_item.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/components/view_image_fab.dart';
import 'package:my_reviewer/src/shared/controllers/full_screen_controller.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/full_screen_scope.dart';
import 'package:provider/provider.dart';

/// Child route of [PageViewerScreens] for viewing OCR transcriptions per
/// scanned page.
///
/// Shares [PageViewerController] with [PageImageScreen] so horizontal
/// swipes keep `currentIndex` synchronized across both modes, and popping from
/// either screen flies the active page back to its matching grid tile.
///
/// Only a window of pages around the current one is loaded. Pages outside it
/// show a spinner until the window slides over them.
class PageTranscriptionScreen extends StatefulWidget {
  const PageTranscriptionScreen({super.key});

  @override
  State<PageTranscriptionScreen> createState() =>
      _PageTranscriptionScreenState();
}

class _PageTranscriptionScreenState extends State<PageTranscriptionScreen> {
  late final PageViewerController _viewerController;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();

    _viewerController = context.read<PageViewerController>();
    _pageController = PageController(
      initialPage: _viewerController.currentIndex,
    );

    _viewerController.addListener(_syncPageController);
  }

  @override
  void dispose() {
    _viewerController.removeListener(_syncPageController);
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController() {
    if (!mounted || !_pageController.hasClients) {
      return;
    }

    final targetIndex = _viewerController.currentIndex;
    final settledPage = _pageController.page?.round();

    if (settledPage != null && settledPage != targetIndex) {
      _pageController.jumpToPage(targetIndex);
    }
  }

  void _handlePageChanged(int index) {
    _viewerController.showPage(index);

    if (!mounted) {
      return;
    }

    final view = View.of(context);
    final direction = Directionality.of(context);
    final name = _viewerController.docAt(index)?.name ?? '';

    SemanticsService.sendAnnouncement(
      view,
      '$name, ${index + 1} / ${_viewerController.totalCount}',
      direction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = context.select<PageViewerController, int>(
      (c) => c.totalCount,
    );

    final isFullScreen = context.select<FullScreenController, bool>(
      (c) => c.isFullScreen,
    );

    return FullScreenScope(
      child: Scaffold(
        appBar: isFullScreen ? null : TranscriptionAppBar(),
        floatingActionButton: isFullScreen ? null : const ViewImageFab(),
        body: SafeArea(
          // When AppBar is shown, Scaffold already accounts for the top notch/status bar.
          // When full-screen hides the AppBar, SafeArea protects the top edge.
          top: isFullScreen,
          // Always protect the bottom edge when edgeToEdge brings the nav bar back.
          bottom: true,
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: totalCount,
                onPageChanged: _handlePageChanged,
                itemBuilder: (context, index) =>
                    TranscriptionPageItem(index: index),
              ),
              if (isFullScreen)
                Positioned(
                  top: 8, // SafeArea already adds the top padding!
                  right: 16,
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.fullscreen_exit),
                    tooltip: t.docs.transcription.actions.exitReadingMode,
                    onPressed: () {
                      context.read<FullScreenController>().exit();
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
