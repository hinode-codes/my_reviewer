// local_transcription_write_repository.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

import 'i_transcription_write_repository.dart';
import 'transcription_row_mapper.dart';

class LocalTranscriptionWriteRepository
    implements ITranscriptionWriteRepository {
  LocalTranscriptionWriteRepository({
    required this.db,
    required this.dao,
    required this.docsDao,
    required this.storageService,
  }) : _layout = GroupStorageLayout(storageService),
       _mapper = const TranscriptionRowMapper();

  final AppDatabase db;
  final ScannedDocumentTranscriptionDao dao;
  final ScannedDocumentDao docsDao;
  final IFileStorageService storageService;
  final GroupStorageLayout _layout;
  final TranscriptionRowMapper _mapper;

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

    final stagedRelativePath = await storageService.saveText(
      content,
      _layout.stagingDirSegments(groupId),
      fileNameWithExtension: '$docId.$ext$stagingSuffix',
    );
    final stagedAbsPath = storageService.resolveAbsolutePath(
      stagedRelativePath,
    );
    final targetAbsPath = _layout.transcriptionAbsolutePath(
      groupId,
      docId,
      ext,
    );

    await storageService.ensureDirectory(
      _layout.transcriptionDirSegments(groupId),
    );

    try {
      await db.transaction(() async {
        await dao.upsertTranscription(
          ScannedDocumentTranscriptionsDbModelCompanion.insert(
            id: existing != null ? Value(existing.id) : Value.absent(),
            docId: docId,
            ext: ext,
            timeMsToTranscribe: Value(timeMsToTranscribe),
            timeMsToRead: Value(timeMsToRead),
            wordCount: Value(wordCount),
            updatedAt: Value(existing != null ? now : null),
          ),
        );

        await alongside?.call();

        await storageService.rename(stagedAbsPath, targetAbsPath);
      });
    } catch (_) {
      storageService.deleteQuietly(stagedAbsPath);

      rethrow;
    }

    if (existing != null && existing.ext != ext) {
      storageService.deleteQuietly(
        _layout.transcriptionAbsolutePath(groupId, docId, existing.ext),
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

    final doc = await docsDao.getDocument(docId);
    final stagedRelativePath = await storageService.saveText(
      content,
      _layout.stagingDirSegments(doc.groupId),
      fileNameWithExtension: '$docId.${existing.ext}$stagingSuffix',
    );
    final stagedAbsPath = storageService.resolveAbsolutePath(
      stagedRelativePath,
    );
    final targetAbsPath = _layout.transcriptionAbsolutePath(
      doc.groupId,
      docId,
      existing.ext,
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

        await storageService.rename(stagedAbsPath, targetAbsPath);
      });
    } catch (_) {
      storageService.deleteQuietly(stagedAbsPath);

      rethrow;
    }
  }

  @override
  Future<void> deleteByDocId(String docId) async {
    await db.transaction(() async {
      final existing = await dao.getByDocId(docId);
      if (existing == null) {
        return;
      }

      final doc = await docsDao.getDocument(docId);
      await dao.deleteByDocId(docId);

      await storageService.delete(
        _layout.transcriptionAbsolutePath(doc.groupId, docId, existing.ext),
      );

      storageService.deleteQuietly(
        _layout.stagingAbsolutePath(
          doc.groupId,
          '$docId.${existing.ext}$stagingSuffix',
        ),
      );
    });
  }
}
