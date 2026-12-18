import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_transcription_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/details/page_details_card.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/details/page_details_formatting.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/image_aspect_ratio_cache.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/image/thumbnail_image.dart';
import 'package:provider/provider.dart';

/// Gallery-style details overlay pushed over the image or transcription viewer.
///
/// Shares [PageViewerController] and [PageViewerTranscriptionController] via
/// [PageViewerShellRouteData] so horizontal swipes keep the active page in sync
/// across views, and tapping or swiping down pops back to the previous view.
class PageDetailsScreen extends StatefulWidget {
  const PageDetailsScreen({super.key});

  @override
  State<PageDetailsScreen> createState() => _PageDetailsScreenState();
}

class _PageDetailsScreenState extends State<PageDetailsScreen>
    with SingleTickerProviderStateMixin {
  static const double _dismissDistance = 120.0;
  static const double _dismissVelocity = 600.0;
  static const double _coverFraction = 0.5;

  late final PageViewerController _viewerController;
  late final PageController _pageController;
  late final AnimationController _resetController;
  Animation<double>? _resetAnimation;

  double _dragOffset = 0.0;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _viewerController = context.read<PageViewerController>();
    _pageController = PageController(
      initialPage: _viewerController.currentIndex,
    );
    _viewerController.addListener(_syncPageController);

    _resetController = AnimationController(
      vsync: this,
      duration: AnimationConstants.sm,
    )..addListener(_onResetTick);
  }

  @override
  void dispose() {
    _viewerController.removeListener(_syncPageController);
    _pageController.dispose();
    _resetController.dispose();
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

  void _onResetTick() {
    final animation = _resetAnimation;
    if (animation == null || !mounted) {
      return;
    }

    setState(() {
      _dragOffset = animation.value;
    });
  }

  void _dismiss() {
    if (_dismissing || !mounted) {
      return;
    }

    _dismissing = true;
    _resetController.stop();
    Navigator.of(context).pop();
  }

  void _updateDragDelta(double deltaDy, double maxHeight) {
    if (_dismissing) {
      return;
    }

    _resetController.stop();
    final next = (_dragOffset + deltaDy).clamp(0.0, maxHeight);
    if (next != _dragOffset) {
      setState(() {
        _dragOffset = next;
      });
    }
  }

  void _finishDrag(double primaryVelocity) {
    if (_dismissing) {
      return;
    }

    if (_dragOffset >= _dismissDistance ||
        primaryVelocity >= _dismissVelocity) {
      _dismiss();
      return;
    }

    if (_dragOffset == 0.0) {
      return;
    }

    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        _dragOffset = 0.0;
      });
      return;
    }

    _resetAnimation = Tween<double>(
      begin: _dragOffset,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _resetController, curve: Curves.easeOut));
    _resetController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final totalCount = context.select<PageViewerController, int>(
      (c) => c.totalCount,
    );
    // Rebuilds pages when the sliding window updates.
    context.select<PageViewerController, int>((c) => c.loadedRevision);

    final screenHeight = MediaQuery.sizeOf(context).height;
    final dragProgress = screenHeight <= 0
        ? 0.0
        : (_dragOffset / screenHeight).clamp(0.0, 1.0);
    final backgroundAlpha = (1.0 - dragProgress * 0.6).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: ColoredBox(
          color: colorScheme.surface.withValues(alpha: backgroundAlpha),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _dismiss,
            child: PageView.builder(
              controller: _pageController,
              itemCount: totalCount,
              onPageChanged: _viewerController.showPage,
              itemBuilder: (context, index) {
                final doc = _viewerController.docAt(index);

                if (doc == null) {
                  return Center(
                    child: CircularProgressIndicator.adaptive(
                      semanticsLabel: t.common.status.loading,
                    ),
                  );
                }

                return _PageDetailsItem(
                  key: ValueKey(doc.id),
                  doc: doc,
                  coverFraction: _coverFraction,
                  maxDragHeight: screenHeight,
                  dragOffset: () => _dragOffset,
                  onDragDelta: (dy) => _updateDragDelta(dy, screenHeight),
                  onDragEnd: _finishDrag,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDetailsItem extends StatefulWidget {
  const _PageDetailsItem({
    super.key,
    required this.doc,
    required this.coverFraction,
    required this.maxDragHeight,
    required this.dragOffset,
    required this.onDragDelta,
    required this.onDragEnd,
  });

  final ScannedDocumentModel doc;
  final double coverFraction;
  final double maxDragHeight;
  final double Function() dragOffset;
  final ValueChanged<double> onDragDelta;
  final ValueChanged<double> onDragEnd;

  @override
  State<_PageDetailsItem> createState() => _PageDetailsItemState();
}

class _PageDetailsItemState extends State<_PageDetailsItem> {
  ImageDimensions? _dimensions;
  int? _fileSizeBytes;
  String? _loadedPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMetadataIfNeeded();
  }

  @override
  void didUpdateWidget(_PageDetailsItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doc.groupId != widget.doc.groupId ||
        oldWidget.doc.id != widget.doc.id ||
        oldWidget.doc.ext != widget.doc.ext) {
      _loadMetadataIfNeeded();
    }
  }

  void _loadMetadataIfNeeded() {
    final viewer = context.read<PageViewerController>();
    final absolutePath = viewer.absolutePathFor(widget.doc);

    if (_loadedPath == absolutePath) {
      return;
    }

    _loadedPath = absolutePath;
    _dimensions = ImageAspectRatioCache.peekDimensions(absolutePath);
    _fileSizeBytes = null;

    _resolveMetadata(absolutePath);
  }

  Future<void> _resolveMetadata(String absolutePath) async {
    final dimensionsFuture = ImageAspectRatioCache.resolveDimensions(
      absolutePath,
    );
    final fileSizeFuture = File(absolutePath)
        .length()
        .then<int?>((len) => len)
        .catchError((_) => null);

    final (dims, sizeBytes) = await (dimensionsFuture, fileSizeFuture).wait;

    if (!mounted || _loadedPath != absolutePath) {
      return;
    }

    setState(() {
      _dimensions = dims;
      _fileSizeBytes = sizeBytes;
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is OverscrollNotification) {
      if (notification.overscroll < 0 || widget.dragOffset() > 0) {
        widget.onDragDelta(-notification.overscroll);
      }
    } else if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta;
      if (delta != null && delta > 0 && widget.dragOffset() > 0) {
        widget.onDragDelta(-delta);
      }
    } else if (notification is ScrollEndNotification) {
      if (widget.dragOffset() > 0) {
        widget.onDragEnd(notification.dragDetails?.primaryVelocity ?? 0);
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewer = context.read<PageViewerController>();
    final imagePath = viewer.absolutePathFor(widget.doc);

    final transcriptionState = context
        .select<PageViewerTranscriptionController, PageTranscriptionState>(
          (c) => c.stateFor(widget.doc.id),
        );
    final transcriptionRow = context
        .select<
          PageViewerTranscriptionController,
          ScannedDocumentTranscriptionModel?
        >((c) {
          c.metadataRevision;
          return c.transcriptionFor(widget.doc.id);
        });

    final transcriptionPath = transcriptionRow == null
        ? null
        : viewer.transcriptionAbsolutePathFor(widget.doc, transcriptionRow.ext);

    final pathStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final coverHeight = constraints.maxHeight * widget.coverFraction;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) =>
                  widget.onDragDelta(details.delta.dy),
              onVerticalDragEnd: (details) =>
                  widget.onDragEnd(details.primaryVelocity ?? 0),
              onVerticalDragCancel: () => widget.onDragEnd(0),
              child: SizedBox(
                height: coverHeight,
                width: double.infinity,
                child: ClipRect(
                  child: _CoverPageImage(absolutePath: imagePath),
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScrollNotification,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatDetailsDateTime(widget.doc.createdAt),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        PageDetailsCard(
                          docName: widget.doc.name,
                          dimensions: _dimensions,
                          fileSizeBytes: _fileSizeBytes,
                          transcriptionRow: transcriptionRow,
                          transcriptionState: transcriptionState,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          t.docs.viewer.details.path(path: imagePath),
                          style: pathStyle,
                        ),
                        if (transcriptionPath != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            t.docs.viewer.details.transcriptionPath(
                              path: transcriptionPath,
                            ),
                            style: pathStyle,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoverPageImage extends StatelessWidget {
  const _CoverPageImage({required this.absolutePath});

  final String absolutePath;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Image.file(
      File(absolutePath),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (context, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Center(child: Icon(Icons.broken_image_outlined)),
      ),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || reduceMotion) {
          return child;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            ThumbnailImage(path: absolutePath, fit: BoxFit.cover),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: AnimationConstants.sm,
              child: child,
            ),
          ],
        );
      },
    );
  }
}
