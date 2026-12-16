import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class EmptyContentExportException implements Exception {
  const EmptyContentExportException();
}

class ExportedArchive {
  const ExportedArchive({
    required this.file,
    required this.fileName,
    required this.fileCount,
  });

  final File file;
  final String fileName;
  final int fileCount;
}

class ContentArchiveExportService {
  const ContentArchiveExportService();

  Future<ExportedArchive> exportAllAsZip() async {
    final docsDir = await getApplicationDocumentsDirectory();
    if (!await docsDir.exists()) {
      throw const EmptyContentExportException();
    }

    final timestamp = _formatTimestamp(DateTime.now());
    final fileName = 'my_reviewer_export_$timestamp.zip';
    final tempDir = await getTemporaryDirectory();
    final outputPath = p.join(tempDir.path, fileName);

    final fileCount = await Isolate.run(
      () => _zipDirectory(docsDir.path, outputPath),
    );

    if (fileCount == 0) {
      throw const EmptyContentExportException();
    }

    return ExportedArchive(
      file: File(outputPath),
      fileName: fileName,
      fileCount: fileCount,
    );
  }

  static int _zipDirectory(String rootPath, String outputPath) {
    final rootDir = Directory(rootPath);
    if (!rootDir.existsSync()) {
      return 0;
    }

    final archive = Archive();
    var fileCount = 0;

    for (final entity in rootDir.listSync(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File) continue;

      final relativePath = p.relative(entity.path, from: rootPath);
      final segments = p.split(relativePath);

      // Skip in-flight staging files.
      if (segments.contains('.staging')) continue;

      final zipEntryPath = p.posix.joinAll(segments);
      final bytes = entity.readAsBytesSync();
      archive.addFile(ArchiveFile(zipEntryPath, bytes.length, bytes));
      fileCount++;
    }

    if (fileCount == 0) {
      return 0;
    }

    final encoded = ZipEncoder().encode(archive);
    File(outputPath).writeAsBytesSync(encoded, flush: true);

    return fileCount;
  }

  static String _formatTimestamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y$m${d}_$h$min';
  }
}
