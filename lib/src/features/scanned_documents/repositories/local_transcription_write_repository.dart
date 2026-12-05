import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:path/path.dart' as p;

import 'i_transcription_write_repository.dart';
import 'transcription_row_mapper.dart';

class LocalTranscriptionWriteRepository
    implements ITranscriptionWriteRepository {
  const LocalTranscriptionWriteRepository({
    required this.db,
    required this.dao,
    required this.storageService,
  }) : _mapper = const TranscriptionRowMapper();

  final AppDatabase db;
  final ScannedDocumentTranscriptionDao dao;
  final IFileStorageService storageService;
  final TranscriptionRowMapper _mapper;

  static const String rootFolder = 'transcriptions';

  List<String> _groupSegments(String groupId) => [rootFolder, groupId];

  String _groupRelativePath(String groupId) => p.join(rootFolder, groupId);

  // Suffix for the file written before the DB work; it replaces the real file
  // only once everything else has succeeded.
  static const String stagingSuffix = '.tmp';

  @override
  Future<ScannedDocumentTranscriptionModel> saveTranscription({
    required String groupId,
    required String docId,
    required String content,
    required int timeMsToTranscribe,
    required int timeMsToRead,
    required int wordCount,
    String ext = 'txt',
    Future<void> Function()? alongside,
  }) async {
    final existing = await dao.getByDocId(docId);
    final now = DateTime.now();

    final stagedPath = await storageService.saveText(
      content,
      _groupSegments(groupId),
      fileNameWithExtension: '$docId.$ext$stagingSuffix',
    );
    final targetPath = p.withoutExtension(stagedPath);

    try {
      await db.transaction(() async {
        await dao.upsertTranscription(
          ScannedDocumentTranscriptionsDbModelCompanion.insert(
            id: existing != null ? Value(existing.id) : Value.absent(),
            docId: docId,
            relativePath: targetPath,
            ext: ext,
            timeMsToTranscribe: Value(timeMsToTranscribe),
            timeMsToRead: Value(timeMsToRead),
            wordCount: Value(wordCount),
            updatedAt: Value(existing != null ? now : null),
          ),
        );

        await alongside?.call();

        // Last step on purpose: if this throws, the transaction rolls back and
        // the previous file is still in place. rename replaces an existing file.
        await storageService.rename(
          storageService.resolveAbsolutePath(stagedPath),
          storageService.resolveAbsolutePath(targetPath),
        );
      });
    } catch (_) {
      storageService.deleteQuietly(
        storageService.resolveAbsolutePath(stagedPath),
      );

      rethrow;
    }

    if (existing != null && existing.relativePath != targetPath) {
      storageService.deleteQuietly(
        storageService.resolveAbsolutePath(existing.relativePath),
      );
    }

    final saved = await dao.getByDocId(docId);

    return _mapper.model(saved!);
  }

  @override
  Future<void> updateTranscriptionContent({
    required String docId,
    required String content,
    required int timeMsToRead,
    required int wordCount,
  }) async {
    final existing = await dao.getByDocId(docId);

    if (existing == null) {
      return;
    }

    final stagedPath = await storageService.saveText(
      content,
      p.split(p.dirname(existing.relativePath)),
      fileNameWithExtension:
          '${p.basename(existing.relativePath)}$stagingSuffix',
    );

    try {
      await db.transaction(() async {
        await dao.updateTranscription(
          docId,
          ScannedDocumentTranscriptionsDbModelCompanion(
            timeMsToRead: Value(timeMsToRead),
            wordCount: Value(wordCount),
            updatedAt: Value(DateTime.now()),
          ),
        );

        // Last step: if this throws, the metadata update rolls back with it.
        await storageService.rename(
          storageService.resolveAbsolutePath(stagedPath),
          storageService.resolveAbsolutePath(existing.relativePath),
        );
      });
    } catch (_) {
      storageService.deleteQuietly(
        storageService.resolveAbsolutePath(stagedPath),
      );

      rethrow;
    }
  }

  @override
  Future<void> deleteByDocId(String docId) async {
    await db.transaction(() async {
      final existing = await dao.getByDocId(docId);

      if (existing != null) {
        await dao.deleteByDocId(docId);
        await storageService.delete(
          storageService.resolveAbsolutePath(existing.relativePath),
        );

        storageService.deleteQuietly(
          storageService.resolveAbsolutePath(
            '${existing.relativePath}$stagingSuffix',
          ),
        );
      }
    });
  }

  @override
  Future<void> deleteGroupFolder(String groupId) async {
    await storageService.delete(
      storageService.resolveAbsolutePath(_groupRelativePath(groupId)),
      recursive: true,
    );
  }
}
