import 'dart:ui' as ui;

typedef ImageDimensions = ({int width, int height});

class ImageAspectRatioCache {
  const ImageAspectRatioCache._();

  static const double fallbackAspectRatio = 0.75;

  static final Map<String, ImageDimensions> _dimensions = {};
  static final Map<String, Future<ImageDimensions?>> _inFlight = {};

  /// Synchronous lookup if this image header was already decoded.
  static ImageDimensions? peekDimensions(String absolutePath) =>
      _dimensions[absolutePath];

  /// Synchronous aspect ratio lookup if this image header was already decoded.
  static double? peek(String absolutePath) {
    final dims = _dimensions[absolutePath];
    return dims == null ? null : dims.width / dims.height;
  }

  /// Reads the image header once and caches its pixel dimensions in memory.
  static Future<ImageDimensions?> resolveDimensions(String absolutePath) {
    final existing = _dimensions[absolutePath];
    if (existing != null) {
      return Future.value(existing);
    }

    return _inFlight.putIfAbsent(
      absolutePath,
      () => _decodeHeader(absolutePath).whenComplete(() {
        _inFlight.remove(absolutePath);
      }),
    );
  }

  /// Reads the image header once and caches `width / height` in memory.
  static Future<double> resolve(String absolutePath) async {
    final dims = await resolveDimensions(absolutePath);
    if (dims == null) {
      return fallbackAspectRatio;
    }

    return dims.width / dims.height;
  }

  static Future<ImageDimensions?> _decodeHeader(String absolutePath) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(absolutePath);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        try {
          if (descriptor.width > 0 && descriptor.height > 0) {
            final dims = (width: descriptor.width, height: descriptor.height);
            _dimensions[absolutePath] = dims;
            return dims;
          }
        } finally {
          descriptor.dispose();
        }
      } finally {
        buffer.dispose();
      }
    } catch (_) {
      // File may not be readable yet; do not cache so a later call can retry.
    }
    return null;
  }
}
