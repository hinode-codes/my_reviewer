final _unsafeFileNameChars = RegExp(r'[^\w\s.-]');
final _whitespaceRun = RegExp(r'\s+');

/// Turns [rawName] into a file name that is safe to save or share and ends in
/// [extension] (include the dot, e.g. `.md`).
String safeFileName(String rawName, {required String extension}) {
  final safeBaseName = rawName
      .trim()
      .replaceAll(_unsafeFileNameChars, '_')
      .replaceAll(_whitespaceRun, '_');

  return safeBaseName.endsWith(extension)
      ? safeBaseName
      : '$safeBaseName$extension';
}
