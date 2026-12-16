import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:path/path.dart' as p;

class DeckDetailArgs {
  const DeckDetailArgs({required this.deckId, this.initialDeck});

  final String deckId;
  final QuizDeck? initialDeck;
}

class DeckDetailController extends ChangeNotifier {
  DeckDetailController({required DeckDetailArgs args})
    : deckId = args.deckId,
      _deck = args.initialDeck,
      _deckRepo = getIt<DeckRepository>(),
      _storage = getIt<IFileStorageService>() {
    _subscribe();
    unawaited(reload());
  }

  static const int _deckWatchLimit = 200;
  static const List<String> _coverSubDirectory = ['deck_covers'];

  final String deckId;
  final DeckRepository _deckRepo;
  final IFileStorageService _storage;

  StreamSubscription<List<DeckSummary>>? _decksSub;
  bool _disposed = false;

  QuizDeck? _deck;
  QuizDeck? get deck => _deck;

  int? _questionCount;
  int? get questionCount => _questionCount;

  bool _isUpdatingCover = false;
  bool get isUpdatingCover => _isUpdatingCover;

  bool get hasCustomCover => _deck?.cover?.kind == DeckCoverKind.image;

  void _subscribe() {
    _decksSub = _deckRepo.watchDecks(limit: _deckWatchLimit).listen(
      (summaries) {
        if (_disposed) return;
        for (final summary in summaries) {
          if (summary.deck.id == deckId) {
            _deck = summary.deck;
            _questionCount = summary.questionCount;
            notifyListeners();
            return;
          }
        }
      },
      onError: (Object err) =>
          logger.error('Failed watching deck $deckId: $err'),
    );
  }

  Future<void> reload() async {
    try {
      final latest = await _deckRepo.getById(deckId);
      if (_disposed || latest == null) return;
      _deck = latest;
      notifyListeners();
    } catch (err) {
      logger.error('Failed loading deck $deckId: $err');
    }
  }

  Future<void> saveCoverIcon(String iconName) async {
    if (_isUpdatingCover) return;

    _isUpdatingCover = true;
    notifyListeners();

    final oldCover = _deck?.cover;

    try {
      await _deckRepo.setCover(
        deckId,
        DeckCover(kind: DeckCoverKind.icon, reference: iconName),
      );
      _deleteCoverFileIfImage(oldCover);
      await reload();
    } catch (err) {
      logger.error('Failed updating icon cover for deck $deckId: $err');
    } finally {
      _isUpdatingCover = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> saveCoverFromFile(PlatformFile picked) async {
    if (_isUpdatingCover) return;

    _isUpdatingCover = true;
    notifyListeners();

    final oldCover = _deck?.cover;

    try {
      final fileBaseName = '${deckId}_${DateTime.now().millisecondsSinceEpoch}';
      final String relativePath;

      if (picked.path != null) {
        relativePath = await _storage.saveFile(
          picked.path!,
          _coverSubDirectory,
          fileNameWithoutExtension: fileBaseName,
        );
      } else {
        final bytes = await picked.readAsBytes();
        final dir = await _storage.ensureDirectory(_coverSubDirectory);
        final ext = p.extension(picked.name).isNotEmpty
            ? p.extension(picked.name)
            : '.jpg';
        final fileName = '$fileBaseName$ext';
        await File(p.join(dir.path, fileName)).writeAsBytes(bytes, flush: true);
        relativePath = p.joinAll([..._coverSubDirectory, fileName]);
      }

      await _deckRepo.setCover(
        deckId,
        DeckCover(kind: DeckCoverKind.image, reference: relativePath),
      );

      _deleteCoverFileIfImage(oldCover);
      await reload();
    } catch (err) {
      logger.error('Failed updating cover for deck $deckId: $err');
    } finally {
      _isUpdatingCover = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> removeCover() async {
    if (_isUpdatingCover) return;

    _isUpdatingCover = true;
    notifyListeners();

    final oldCover = _deck?.cover;

    try {
      await _deckRepo.clearCover(deckId);
      _deleteCoverFileIfImage(oldCover);
      await reload();
    } catch (err) {
      logger.error('Failed removing cover for deck $deckId: $err');
    } finally {
      _isUpdatingCover = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> deleteDeck() async {
    final cover = _deck?.cover;
    await _deckRepo.delete(deckId);
    _deleteCoverFileIfImage(cover);
  }

  void _deleteCoverFileIfImage(DeckCover? cover) {
    if (cover != null && cover.kind == DeckCoverKind.image) {
      _storage.deleteQuietly(_storage.resolveAbsolutePath(cover.reference));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_decksSub?.cancel());
    super.dispose();
  }
}
