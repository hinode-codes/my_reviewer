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
  static const String jsonlExt = 'jsonl';

  @override
  Future<ScannedDocumentTranscriptionModel> saveTranscription({
    required String groupId,
    required String docId,
    required String content,
    String? jsonlContent,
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

    String? stagedJsonlAbsPath;
    String? targetJsonlAbsPath;
    if (jsonlContent != null) {
      final stagedJsonlRelPath = await storageService.saveText(
        jsonlContent,
        _layout.stagingDirSegments(groupId),
        fileNameWithExtension: '$docId.$jsonlExt$stagingSuffix',
      );
      stagedJsonlAbsPath = storageService.resolveAbsolutePath(
        stagedJsonlRelPath,
      );
      targetJsonlAbsPath = _layout.transcriptionAbsolutePath(
        groupId,
        docId,
        jsonlExt,
      );
    }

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
        if (stagedJsonlAbsPath != null && targetJsonlAbsPath != null) {
          await storageService.rename(stagedJsonlAbsPath, targetJsonlAbsPath);
        }
      });
    } catch (_) {
      storageService.deleteQuietly(stagedAbsPath);
      if (stagedJsonlAbsPath != null) {
        storageService.deleteQuietly(stagedJsonlAbsPath);
      }

      rethrow;
    }

    if (existing != null && existing.ext != ext && existing.ext != jsonlExt) {
      storageService.deleteQuietly(
        _layout.transcriptionAbsolutePath(groupId, docId, existing.ext),
      );
    }

    // Remove stale .jsonl if a re-transcription fell back to plain text.
    if (jsonlContent == null) {
      storageService.deleteQuietly(
        _layout.transcriptionAbsolutePath(groupId, docId, jsonlExt),
      );
    }

    final saved = await dao.getByDocId(docId);

    return _mapper.model(saved!);
  }

  @override
  Future<void> updateTranscriptionContent({
    required String docId,
    required String content,
    String? jsonlContent,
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

    String? stagedJsonlAbsPath;
    String? targetJsonlAbsPath;
    if (jsonlContent != null) {
      final stagedJsonlRelPath = await storageService.saveText(
        jsonlContent,
        _layout.stagingDirSegments(doc.groupId),
        fileNameWithExtension: '$docId.$jsonlExt$stagingSuffix',
      );
      stagedJsonlAbsPath = storageService.resolveAbsolutePath(
        stagedJsonlRelPath,
      );
      targetJsonlAbsPath = _layout.transcriptionAbsolutePath(
        doc.groupId,
        docId,
        jsonlExt,
      );
    }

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
        if (stagedJsonlAbsPath != null && targetJsonlAbsPath != null) {
          await storageService.rename(stagedJsonlAbsPath, targetJsonlAbsPath);
        }
      });
    } catch (_) {
      storageService.deleteQuietly(stagedAbsPath);
      if (stagedJsonlAbsPath != null) {
        storageService.deleteQuietly(stagedJsonlAbsPath);
      }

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
        _layout.transcriptionAbsolutePath(doc.groupId, docId, jsonlExt),
      );

      storageService.deleteQuietly(
        _layout.stagingAbsolutePath(
          doc.groupId,
          '$docId.${existing.ext}$stagingSuffix',
        ),
      );

      storageService.deleteQuietly(
        _layout.stagingAbsolutePath(
          doc.groupId,
          '$docId.$jsonlExt$stagingSuffix',
        ),
      );
    });
  }
}
