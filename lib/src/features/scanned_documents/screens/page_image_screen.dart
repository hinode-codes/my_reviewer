import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/delete_page_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_action_bar.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/page_more_menu_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/share_image_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/page_action/view_transcription_action.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/page_flight_shuttle.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/hero_tags.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/zoom.dart';
import 'package:my_reviewer/src/shared/ui/fading_chrome.dart';
import 'package:my_reviewer/src/shared/ui/zoom/zoomable_page.dart';
import 'package:my_reviewer/src/shared/ui/zoom/zoomable_page_view.dart';
import 'package:provider/provider.dart';

/// Full-screen scanned page image viewer.
///
/// Shares [PageViewerController] with the transcription and details routes via
/// the parent shell route so swiping pages in any view keeps `currentIndex`
/// synchronized, and popping from either flies the active page back to its
/// matching grid tile.
///
/// Only a window of pages around the current one is loaded. Pages outside it
/// show a spinner until the window slides over them.
class DocsPageImageScreen extends StatefulWidget {
  const DocsPageImageScreen({super.key});

  @override
  State<DocsPageImageScreen> createState() => _DocsPageImageScreenState();
}

class _DocsPageImageScreenState extends State<DocsPageImageScreen> {
  late final PageController _pageController;
  late final PageViewerController _viewerController;
  ChromeVisibility _chrome = ChromeVisibility.shown;

  @override
  void initState() {
    super.initState();
    _viewerController = context.read<PageViewerController>();
    _pageController = PageController(
      initialPage: _viewerController.currentIndex,
    );
    _viewerController.addListener(_syncPageController);

    if (_viewerController.zoom != PageZoom.fitted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _viewerController.setZoom(PageZoom.fitted);
        }
      });
    }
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

  void _toggleChrome() {
    setState(() {
      _chrome = _chrome.toggled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final totalCount = context.select<PageViewerController, int>(
      (c) => c.totalCount,
    );
    final currentIndex = context.select<PageViewerController, int>(
      (c) => c.currentIndex,
    );
    final zoom = context.select<PageViewerController, PageZoom>((c) => c.zoom);
    // Rebuilds the pages when the window loads or slides. The value itself
    // is unused; the loaded pages are read through docAt below.
    context.select<PageViewerController, int>((c) => c.loadedRevision);

    final currentDoc = _viewerController.docAt(currentIndex);
    final scrim = colorScheme.scrim.withValues(
      alpha: DocsUiConstants.viewerChromeScrimAlpha,
    );

    return Scaffold(
      backgroundColor: colorScheme.scrim,
      extendBodyBehindAppBar: true,
      extendBody: true,
      // Same fade as the app bar, so tapping the image hides both.
      bottomNavigationBar: FadingChrome(
        visibility: _chrome,
        child: PageActionBar(
          backgroundColor: scrim,
          foregroundColor: colorScheme.onPrimary,
          actions: const [
            ShareImageAction(),
            DeletePageAction(),
            ViewTranscriptionAction(),
            PageMoreMenuAction(),
          ],
        ),
      ),
      appBar: FadingAppBar(
        visibility: _chrome,
        child: AppBar(
          backgroundColor: scrim,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentDoc?.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${currentIndex + 1} / $totalCount',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _toggleChrome,
        child: ZoomablePageView(
          controller: _pageController,
          itemCount: totalCount,
          currentIndex: currentIndex,
          zoom: zoom,
          onPageChanged: _viewerController.showPage,
          pageAnnouncementBuilder: (index, total) =>
              '${_viewerController.docAt(index)?.name ?? ''}, '
              '${index + 1} / $total',
          itemBuilder: (context, index, zoomKey) {
            final doc = _viewerController.docAt(index);

            if (doc == null) {
              return Center(
                child: CircularProgressIndicator.adaptive(
                  semanticsLabel: t.common.status.loading,
                ),
              );
            }

            final absolutePath = _viewerController.absolutePathFor(doc);
            final isCurrent = index == currentIndex;

            return HeroMode(
              enabled: isCurrent,
              child: Hero(
                tag: pageHeroTag(doc.groupId, absolutePath),
                transitionOnUserGestures: true,
                flightShuttleBuilder: buildPageFlightShuttle(absolutePath),
                child: ZoomablePage(
                  key: zoomKey,
                  isActive: isCurrent,
                  isZoomed: zoom == PageZoom.zoomed,
                  onZoomChanged: _viewerController.setZoom,
                  maxScale: DocsUiConstants.viewerMaxScale,
                  doubleTapScale: DocsUiConstants.viewerDoubleTapScale,
                  semanticLabel: '${doc.name}, ${index + 1} / $totalCount',
                  child: SizedBox.expand(
                    child: FullPageImage(absolutePath: absolutePath),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
