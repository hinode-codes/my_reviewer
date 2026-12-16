class OcrEngineConfig {
  const OcrEngineConfig._();

  static const Duration firstTokenTimeout = Duration(minutes: 10);
  static const int maxImageDimension = 1528;
  static const int jpegQuality = 96;
  static const Duration retryBackoff = Duration(seconds: 10);
  static const Duration maxRetryDelay = Duration(minutes: 2);
}
