// lib/src/features/learn/services/quiz_source_loader.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_layout.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

class PreparedQuizPageImage {
  const PreparedQuizPageImage({
    required this.docId,
    required this.mimeType,
    required this.bytes,
  });

  final String docId;
  final String mimeType;
  final Uint8List bytes;
}

class PreparedQuizMaterial {
  const PreparedQuizMaterial({
    required this.combinedText,
    required this.images,
    required this.primarySourceDocId,
    this.sourceDocIds = const [],
  });

  final String combinedText;
  final List<PreparedQuizPageImage> images;

  /// Provenance doc ID recorded on generated questions when generated from a
  /// single page (or the first page of a selection).
  final String? primarySourceDocId;

  /// Every existing scanned document ID loaded for this generation job.
  final List<String> sourceDocIds;

  bool get isEmpty => combinedText.trim().isEmpty && images.isEmpty;
}

class QuizSourceLoader {
  QuizSourceLoader({
    required this._documentDao,
    required this._transcriptionDao,
    required this._storageLayout,
    required this._storageService,
  });

  final ScannedDocumentDao _documentDao;
  final ScannedDocumentTranscriptionDao _transcriptionDao;
  final GroupStorageLayout _storageLayout;
  final IFileStorageService _storageService;

  Future<PreparedQuizMaterial> load(QuizGenerationJobPayload payload) async {
    final textSections = <String>[];
    final images = <PreparedQuizPageImage>[];

    final rawNotes = payload.sourceText?.trim();
    if (rawNotes != null && rawNotes.isNotEmpty) {
      textSections.add(rawNotes);
    }

    final docs = await _resolveDocuments(payload);

    for (var i = 0; i < docs.length; i++) {
      final doc = docs[i];
      String? transcribedText;

      if (payload.preferTranscriptions) {
        transcribedText = await _readTranscriptionPlainText(doc);
      }

      if (transcribedText != null && transcribedText.trim().isNotEmpty) {
        textSections.add('--- Page ${i + 1} ---\n${transcribedText.trim()}');
      } else {
        final imageBytes = await _compressPageImage(doc);
        images.add(
          PreparedQuizPageImage(
            docId: doc.id,
            mimeType: ocrImageMimeType,
            bytes: imageBytes,
          ),
        );
      }
    }

    for (var i = 0; i < payload.tempImagePaths.length; i++) {
      final path = payload.tempImagePaths[i];
      if (!await File(path).exists()) {
        continue;
      }

      final imageBytes = await _compressImageFile(path);
      images.add(
        PreparedQuizPageImage(
          docId: 'temp_$i',
          mimeType: ocrImageMimeType,
          bytes: imageBytes,
        ),
      );
    }

    return PreparedQuizMaterial(
      combinedText: textSections.join('\n\n'),
      images: images,
      primarySourceDocId: docs.isNotEmpty ? docs.first.id : null,
      sourceDocIds: [for (final doc in docs) doc.id],
    );
  }

  Future<Uint8List> _compressPageImage(ScannedDocumentsDbModelData doc) {
    final absPath = _storageLayout.pageAbsolutePath(
      doc.groupId,
      doc.id,
      doc.ext,
    );
    return _compressImageFile(absPath);
  }

  Future<Uint8List> _compressImageFile(String absPath) async {
    final compressed = await FlutterImageCompress.compressWithFile(
      absPath,
      minWidth: OcrEngineConfig.maxImageDimension,
      minHeight: OcrEngineConfig.maxImageDimension,
      quality: OcrEngineConfig.jpegQuality,
    );
    return compressed ?? await File(absPath).readAsBytes();
  }

  Future<List<ScannedDocumentsDbModelData>> _resolveDocuments(
    QuizGenerationJobPayload payload,
  ) async {
    if (payload.docIds.isNotEmpty) {
      final results = <ScannedDocumentsDbModelData>[];
      for (final docId in payload.docIds) {
        try {
          results.add(await _documentDao.getDocument(docId));
        } on StateError {
          // Page was deleted after the job was queued; skip it.
        }
      }
      return results;
    }

    final groupId = payload.sourceGroupId;
    if (groupId != null && groupId.trim().isNotEmpty) {
      return _documentDao.getDocumentsForGroup(groupId);
    }

    return const [];
  }

  Future<String?> _readTranscriptionPlainText(
    ScannedDocumentsDbModelData doc,
  ) async {
    final row = await _transcriptionDao.getByDocId(doc.id);
    if (row == null) return null;

    final jsonlPath = GroupStorageLayout.buildTranscriptionRelativePath(
      doc.groupId,
      doc.id,
      'jsonl',
    );
    try {
      final rawJsonl = await _storageService.readText(jsonlPath);
      final lines = parseOcrLines(rawJsonl);
      if (lines.isNotEmpty) {
        return layoutToText(lines, fence: OcrTextFence.plain);
      }
      return OcrSvgBuilder.extractPlainText(rawJsonl);
    } catch (_) {
      // Fall back to the saved markdown/text transcription file.
    }

    try {
      final textPath = GroupStorageLayout.buildTranscriptionRelativePath(
        doc.groupId,
        doc.id,
        row.ext,
      );
      return await _storageService.readText(textPath);
    } catch (_) {
      return null;
    }
  }
}
