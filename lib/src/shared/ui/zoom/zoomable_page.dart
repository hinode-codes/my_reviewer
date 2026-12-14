import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/models/zoom.dart';

class ZoomablePage extends StatefulWidget {
  const ZoomablePage({
    super.key,
    required this.isActive,
    required this.isZoomed,
    required this.onZoomChanged,
    required this.maxScale,
    required this.doubleTapScale,
    this.isImage = true,
    this.onScaleChanged,
    this.semanticLabel,
    this.zoomInLabel = 'Zoom in',
    this.zoomOutLabel = 'Reset zoom',
    required this.child,
  });

  final bool isActive;
  final bool isZoomed;
  final ValueChanged<PageZoom> onZoomChanged;
  final double maxScale;
  final double doubleTapScale;

  /// Set to `false` when [child] contains selectable text (e.g. SVG OCR).
  final bool isImage;

  /// Optional live scale callback (`1.0` .. `maxScale`) for driving a slider.
  final ValueChanged<double>? onScaleChanged;

  final String? semanticLabel;
  final String zoomInLabel;
  final String zoomOutLabel;
  final Widget child;

  @override
  State<ZoomablePage> createState() => ZoomablePageState();
}

class ZoomablePageState extends State<ZoomablePage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _doubleTap;

  Animation<Matrix4>? _doubleTapZoom;
  Offset? _doubleTapPosition;
  PinchStart? _takenOverPinch;
  PageZoom _lastReportedZoom = PageZoom.fitted;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformChanged);
    _doubleTap = AnimationController(
      vsync: this,
      duration: AnimationConstants.sm,
    )..addListener(_onDoubleTapTick);
  }

  @override
  void dispose() {
    _doubleTap.removeListener(_onDoubleTapTick);
    _transform.removeListener(_onTransformChanged);
    _doubleTap.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    if (!mounted) return;

    if (widget.isActive) {
      widget.onScaleChanged?.call(
        _transform.value.getMaxScaleOnAxis().clamp(1.0, widget.maxScale),
      );
    }

    if (!widget.isActive || _takenOverPinch != null) {
      return;
    }
    _reportZoom();
  }

  void _reportZoom() {
    if (!mounted) return;

    final next = PageZoomMath.isZoomed(_transform.value)
        ? PageZoom.zoomed
        : PageZoom.fitted;

    if (next == _lastReportedZoom) {
      return;
    }

    _lastReportedZoom = next;
    widget.onZoomChanged(next);

    if (widget.isActive && mounted) {
      final announcement = switch (next) {
        PageZoom.zoomed => widget.zoomInLabel,
        PageZoom.fitted => widget.zoomOutLabel,
      };
      SemanticsService.sendAnnouncement(
        View.of(context),
        announcement,
        Directionality.of(context),
      );
    }
  }

  void setScale(double targetScale) {
    if (!mounted) return;
    final size = context.size;
    if (size == null) return;

    final clamped = targetScale.clamp(1.0, widget.maxScale);
    if (clamped <= 1.001) {
      _doubleTap.stop();
      _transform.value = Matrix4.identity();
      return;
    }

    _doubleTap.stop();
    final current = _transform.value;
    final currentScale = current.getMaxScaleOnAxis();
    final translation = current.getTranslation();
    final center = size.center(Offset.zero);
    final factor = clamped / currentScale;

    final tx = (center.dx - factor * (center.dx - translation.x)).clamp(
      size.width * (1.0 - clamped),
      0.0,
    );
    final ty = (center.dy - factor * (center.dy - translation.y)).clamp(
      size.height * (1.0 - clamped),
      0.0,
    );

    _transform.value = Matrix4.diagonal3Values(clamped, clamped, 1.0)
      ..setTranslationRaw(tx, ty, 0.0);
  }

  void zoomIn([Offset? focal]) {
    if (!mounted) return;
    final size = context.size;
    if (size == null) return;

    _animateTransformTo(
      PageZoomMath.zoomedInAt(
        focal: focal ?? size.center(Offset.zero),
        scale: widget.doubleTapScale,
      ),
    );
  }

  void resetZoom() {
    if (!mounted) return;
    _animateTransformTo(Matrix4.identity());
  }

  void toggleZoom([Offset? focal]) {
    if (!mounted) return;
    if (PageZoomMath.isZoomed(_transform.value)) {
      resetZoom();
    } else {
      zoomIn(focal);
    }
  }

  void _animateTransformTo(Matrix4 target) {
    _doubleTapZoom = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurvedAnimation(parent: _doubleTap, curve: Curves.easeOut));
    _doubleTap.forward(from: 0);
  }

  bool startTakenOverPinch(Iterable<Offset> fingers) {
    if (!mounted) return false;
    final [first, second, ...] = fingers.toList();
    final span = (first - second).distance;
    if (span == 0) return false;

    _takenOverPinch = (span: span, focal: Offset.lerp(first, second, 0.5)!);
    _lastReportedZoom = PageZoom.zoomed;
    widget.onZoomChanged(PageZoom.zoomed);
    return true;
  }

  void followTakenOverPinch(Iterable<Offset> fingers) {
    if (!mounted) return;
    final start = _takenOverPinch;
    final size = context.size;
    if (start == null || size == null || fingers.length < 2) return;

    final [first, second, ...] = fingers.toList();
    _transform.value = PageZoomMath.clampedPinch(
      start: start,
      currentFocal: Offset.lerp(first, second, 0.5)!,
      currentSpan: (first - second).distance,
      viewportSize: size,
      minScale: 1.0,
      maxScale: widget.maxScale,
    );
  }

  void endTakenOverPinch() {
    _takenOverPinch = null;
    if (mounted) {
      _reportZoom();
    }
  }

  void _onDoubleTapTick() {
    if (!mounted) return;
    final zoom = _doubleTapZoom;
    if (zoom != null) {
      _transform.value = zoom.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      image: widget.isImage,
      customSemanticsActions: {
        CustomSemanticsAction(
          label: widget.isZoomed ? widget.zoomOutLabel : widget.zoomInLabel,
        ): toggleZoom,
      },
      child: GestureDetector(
        excludeFromSemantics: widget.isImage,
        onDoubleTapDown: (details) =>
            _doubleTapPosition = details.localPosition,
        onDoubleTap: () => toggleZoom(_doubleTapPosition),
        child: InteractiveViewer(
          transformationController: _transform,
          minScale: 1,
          maxScale: widget.maxScale,
          panEnabled: widget.isActive && widget.isZoomed,
          child: widget.child,
        ),
      ),
    );
  }
}
