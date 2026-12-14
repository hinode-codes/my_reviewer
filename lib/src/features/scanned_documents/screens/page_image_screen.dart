import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/constants/ui_constants.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/move_page_button.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/page_flight_shuttle.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/hero_tags.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/zoom.dart';
import 'package:my_reviewer/src/shared/ui/fading_chrome.dart';
import 'package:my_reviewer/src/shared/ui/zoom/zoomable_page.dart';
import 'package:my_reviewer/src/shared/ui/zoom/zoomable_page_view.dart';
import 'package:provider/provider.dart';

/// Full-screen scanned page image viewer.
///
/// Shares [PageViewerController] with the transcription route via the
/// parent shell route so swiping pages in either view keeps `currentIndex`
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

    return Scaffold(
      backgroundColor: colorScheme.scrim,
      extendBodyBehindAppBar: true,
      floatingActionButton: FadingChrome(
        visibility: _chrome,
        child: const _ViewTranscriptionFab(),
      ),
      appBar: FadingAppBar(
        visibility: _chrome,
        child: AppBar(
          backgroundColor: colorScheme.scrim.withValues(alpha: 0.35),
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
          actions: const [MovePageButton()],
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

class _ViewTranscriptionFab extends StatelessWidget {
  const _ViewTranscriptionFab();

  @override
  Widget build(BuildContext context) {
    final routeTarget = context.select<PageViewerController, (String, String)?>(
      (c) {
        final doc = c.docAt(c.currentIndex);
        return doc == null ? null : (doc.groupId, doc.id);
      },
    );

    return FloatingActionButton.extended(
      icon: const Icon(Icons.text_fields_outlined),
      label: Text(t.docs.transcription.actions.view),
      tooltip: t.docs.transcription.actions.view,
      // Disabled until the current page is loaded, since the route needs
      // its id.
      onPressed: routeTarget == null
          ? null
          : () {
              DocsPageViewerTranscriptionRouteData(
                groupId: routeTarget.$1,
                docId: routeTarget.$2,
                $extra: context
                    .read<PageViewerController>()
                    .loaded
                    .values
                    .toList(),
              ).go(context);
            },
    );
  }
}
