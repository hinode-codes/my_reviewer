import 'dart:ui' as ui;

class ImageAspectRatioCache {
  const ImageAspectRatioCache._();

  static const double fallbackAspectRatio = 0.75;

  static final Map<String, double> _resolved = {};
  static final Map<String, Future<double>> _inFlight = {};

  /// Synchronous lookup if this image header was already decoded.
  static double? peek(String absolutePath) => _resolved[absolutePath];

  /// Reads the image header once and caches `width / height` in memory.
  static Future<double> resolve(String absolutePath) {
    final existing = _resolved[absolutePath];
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

  static Future<double> _decodeHeader(String absolutePath) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(absolutePath);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        try {
          if (descriptor.width > 0 && descriptor.height > 0) {
            final ratio = descriptor.width / descriptor.height;
            _resolved[absolutePath] = ratio;
            return ratio;
          }
        } finally {
          descriptor.dispose();
        }
      } finally {
        buffer.dispose();
      }
    } catch (_) {
      // Fall back to default portrait ratio if the file isn't readable yet.
    }
    return fallbackAspectRatio;
  }
}
