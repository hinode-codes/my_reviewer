import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/page_flight_shuttle.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/hero_tags.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

/// Child route of [PageViewerScreens] for viewing OCR transcriptions per
/// scanned page.
///
/// Shares [PageViewerController] with [PageImageScreen] so horizontal
/// swipes keep `currentIndex` synchronized across both modes, and popping from
/// either screen flies the active page back to its matching grid tile.
///
/// Only a window of pages around the current one is loaded. Pages outside it
/// show a spinner until the window slides over them. The transcription
/// content itself is a placeholder for now: [_PageBody] is where it goes.
class PageTranscriptionScreen extends StatefulWidget {
  const PageTranscriptionScreen({super.key});

  @override
  State<PageTranscriptionScreen> createState() =>
      _PageTranscriptionScreenState();
}

class _PageTranscriptionScreenState extends State<PageTranscriptionScreen> {
  late final PageController _pageController;
  late final PageViewerController _viewerController;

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
    if (!_pageController.hasClients) {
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
    final currentIndex = context.select<PageViewerController, int>(
      (c) => c.currentIndex,
    );
    // Rebuilds the pages when the window loads or slides. The value itself
    // is unused; the loaded pages are read through docAt below.
    context.select<PageViewerController, int>((c) => c.loadedRevision);

    final currentDoc = _viewerController.docAt(currentIndex);

    return Scaffold(
      appBar: AppBar(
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
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: t.docs.transcription.actions.viewImage,
            icon: const Icon(Icons.image_outlined),
            // Disabled until the current page is loaded, since the route
            // needs its id.
            onPressed: currentDoc == null
                ? null
                : () {
                    DocsPageViewerRouteData(
                      groupId: currentDoc.groupId,
                      docId: currentDoc.id,
                    ).go(context);
                  },
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: totalCount,
        onPageChanged: _handlePageChanged,
        itemBuilder: (context, index) {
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

          return ExcludeSemantics(
            excluding: !isCurrent,
            child: HeroMode(
              enabled: isCurrent,
              child: Hero(
                tag: pageHeroTag(doc.groupId, doc.relativePath),
                transitionOnUserGestures: true,
                flightShuttleBuilder: buildPageFlightShuttle(absolutePath),
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  child: const _PageBody(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The transcription content of one page. Empty until the new
/// transcription flow lands; it only keeps the hero a surface to land on.
class _PageBody extends StatelessWidget {
  const _PageBody();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
