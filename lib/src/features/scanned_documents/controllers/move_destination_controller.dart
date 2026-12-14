// controllers/move_destination_controller.dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';

/// Loads the groups pages can move to and performs the move.
class MoveDestinationController extends ChangeNotifier {
  MoveDestinationController({
    required this.fromGroupId,
    required List<String> documentIds,
  }) : _documentIds = List.unmodifiable(documentIds),
       _readRepository = getIt(),
       _writeRepository = getIt() {
    unawaited(_load());
  }

  final String fromGroupId;
  final List<String> _documentIds;
  final IScannedDocumentReadRepository _readRepository;
  final IScannedDocumentWriteRepository _writeRepository;

  int get documentCount => _documentIds.length;

  ItemsStatus _status = ItemsStatus.loading;
  ItemsStatus get status => _status;

  List<ScannedDocumentGroupModel> _destinations = const [];
  List<ScannedDocumentGroupModel> get destinations => _destinations;

  bool _disposed = false;

  Future<void> _load() async {
    try {
      final groups = await _readRepository.watchScannedDocumentGroups().first;

      if (_disposed) {
        return;
      }

      // A page cannot move to the group it is already in.
      _destinations = List.unmodifiable(
        groups.where((group) => group.id != fromGroupId),
      );
      _status = ItemsStatus.ready;
    } catch (error) {
      logger.error('Failed to load move destinations: $error');

      if (_disposed) {
        return;
      }

      _status = ItemsStatus.failed;
    }

    notifyListeners();
  }

  Future<MoveOutcome> move(String toGroupId) {
    return _writeRepository.moveScannedDocuments(
      fromGroupId: fromGroupId,
      toGroupId: toGroupId,
      documentIds: _documentIds,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
