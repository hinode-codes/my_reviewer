import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:path/path.dart' as p;

class GroupStorageLayout {
  const GroupStorageLayout(this._storage);

  final IFileStorageService _storage;

  static const String rootFolder = 'groups';
  static const String pagesFolder = 'pages';
  static const String transcriptionsFolder = 'transcriptions';
  static const String stagingFolder = '.staging';

  static String buildGroupRelativePath(String groupId) =>
      p.join(rootFolder, groupId);

  static String buildPageRelativePath(
    String groupId,
    String docId,
    String ext,
  ) => p.join(rootFolder, groupId, pagesFolder, '$docId.$ext');

  static String buildTranscriptionRelativePath(
    String groupId,
    String docId,
    String ext,
  ) => p.join(rootFolder, groupId, transcriptionsFolder, '$docId.$ext');

  List<String> groupSegments(String groupId) => [rootFolder, groupId];

  String groupRelativePath(String groupId) => buildGroupRelativePath(groupId);

  String groupAbsolutePath(String groupId) =>
      _storage.resolveAbsolutePath(groupRelativePath(groupId));

  List<String> pageDirSegments(String groupId) => [
    rootFolder,
    groupId,
    pagesFolder,
  ];

  String pageRelativePath(String groupId, String docId, String ext) =>
      buildPageRelativePath(groupId, docId, ext);

  String pageAbsolutePath(String groupId, String docId, String ext) =>
      _storage.resolveAbsolutePath(pageRelativePath(groupId, docId, ext));

  List<String> transcriptionDirSegments(String groupId) => [
    rootFolder,
    groupId,
    transcriptionsFolder,
  ];

  String transcriptionRelativePath(String groupId, String docId, String ext) =>
      buildTranscriptionRelativePath(groupId, docId, ext);

  String transcriptionAbsolutePath(String groupId, String docId, String ext) =>
      _storage.resolveAbsolutePath(
        transcriptionRelativePath(groupId, docId, ext),
      );

  List<String> stagingDirSegments(String groupId) => [
    rootFolder,
    groupId,
    stagingFolder,
  ];

  String stagingAbsolutePath(String groupId, String fileName) =>
      _storage.resolveAbsolutePath(
        p.join(rootFolder, groupId, stagingFolder, fileName),
      );
}
