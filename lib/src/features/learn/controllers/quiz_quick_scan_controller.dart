import 'dart:math' as math;

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/stats_selection_feed.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/scanned_documents/services/i_document_scanner_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';

typedef QuickScanOutcome = ({int added, int dropped, bool failed});

/// Session state for "Scan & generate": holds up to [maxImages] temporary
/// ML Kit image paths, selection state for immediate removal, and whether
/// the scans should also be saved to Documents after generation completes.
class QuizQuickScanController extends ChangeNotifier {
  QuizQuickScanController({
    this.targetDeckId,
    IDocumentScannerService? scannerService,
  }) : _scannerService = scannerService ?? getIt<IDocumentScannerService>();

  static const int maxImages = 20;

  final String? targetDeckId;
  final IDocumentScannerService _scannerService;

  final StatsSelectionFeed<String> _selectionFeed = StatsSelectionFeed<String>(
    keyOf: (path) => path,
  );

  SelectableItems<String> get selection => _selectionFeed.selection;

  List<String> _imagePaths = const [];
  List<String> get imagePaths => _imagePaths;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  bool _saveDocuments = false;
  bool get saveDocuments => _saveDocuments;

  bool _disposed = false;

  int get remainingSlots => math.max(0, maxImages - _imagePaths.length);
  bool get isAtLimit => _imagePaths.length >= maxImages;
  bool get canScanMore => !_isScanning && !isAtLimit;
  bool get canContinue => !_isScanning && _imagePaths.isNotEmpty;

  void setSaveDocuments(bool value) {
    if (_saveDocuments == value) return;
    _saveDocuments = value;
    notifyListeners();
  }

  Future<QuickScanOutcome> scanMore() async {
    if (!canScanMore) {
      return (added: 0, dropped: 0, failed: false);
    }

    _isScanning = true;
    notifyListeners();

    try {
      final scanned = await _scannerService.scanDocument(
        pageLimit: remainingSlots,
      );
      if (_disposed) {
        return (added: 0, dropped: 0, failed: false);
      }

      if (scanned == null || scanned.isEmpty) {
        return (added: 0, dropped: 0, failed: false);
      }

      final existing = _imagePaths.toSet();
      final uniqueNew = <String>[
        for (final path in scanned)
          if (existing.add(path)) path,
      ];

      final allowedCount = math.min(uniqueNew.length, remainingSlots);
      final dropped = uniqueNew.length - allowedCount;

      if (allowedCount > 0) {
        _imagePaths = List.unmodifiable([
          ..._imagePaths,
          ...uniqueNew.take(allowedCount),
        ]);
        _selectionFeed.update(_imagePaths);
      }

      return (added: allowedCount, dropped: dropped, failed: false);
    } catch (error) {
      logger.error('Quick scan failed: $error');
      return (added: 0, dropped: 0, failed: true);
    } finally {
      _isScanning = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  void removeSelected() {
    if (_isScanning) return;
    final selectedKeys = _selectionFeed.selection.selectedItems.toSet();
    if (selectedKeys.isEmpty) return;

    _imagePaths = List.unmodifiable([
      for (final path in _imagePaths)
        if (!selectedKeys.contains(path)) path,
    ]);
    _selectionFeed.update(_imagePaths);
    _selectionFeed.selection.exitSelectionMode();
    notifyListeners();
  }

  QuizGenerationSource? buildSource() {
    if (_imagePaths.isEmpty) return null;
    return QuizGenerationSource(
      tempImagePaths: _imagePaths,
      saveScannedDocuments: _saveDocuments,
      targetDeckId: targetDeckId,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _selectionFeed.dispose();
    super.dispose();
  }
}
