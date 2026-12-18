import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';
import 'package:my_reviewer/src/shared/models/zoom.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

/// What the page viewer is opened with, as one get_it factory parameter
/// (get_it passes at most two).
///
/// [loadedDocuments] are the pages the grid already had, oldest first,
/// starting at the group's first page. They make the viewer ready on its
/// first frame so the hero has something to land on; the live window
/// replaces them as soon as it arrives.
typedef DocsPageViewerArgs = ({
  String groupId,
  String docId,
  List<ScannedDocumentModel>? loadedDocuments,
});

/// The page viewer's state: a sliding window of the group's pages and which
/// one is showing.
///
/// Every index is a position in the whole group, not in the window, so
/// toggling between the image, transcription, and details routes keeps the
/// same page. The window is a live query anchored on the current page; swiping
/// re-anchors it, so it follows the user without ever loading the whole
/// group.
class PageViewerController extends ChangeNotifier {
  PageViewerController({
    required this._readRepository,
    required this._storageService,
    required this._groupId,
    required this._docId,
    List<ScannedDocumentModel>? loadedDocuments,
  }) {
    if (loadedDocuments != null) {
      _seed(loadedDocuments);
    }
  }

  /// Pages watched on each side of the current one, so a swipe rarely meets
  /// a placeholder.
  static const _windowRadius = 5;

  final IScannedDocumentReadRepository _readRepository;
  final IFileStorageService _storageService;
  final String _groupId;
  final String _docId;

  ItemsStatus _status = ItemsStatus.loading;

  /// Failed when the first window could not be watched, or does not contain
  /// the page asked for.
  ItemsStatus get status => _status;

  /// Index in the whole group -> its document, for the pages in the window.
  final Map<int, ScannedDocumentModel> _loaded = {};
  Map<int, ScannedDocumentModel> get loaded => Map.unmodifiable(_loaded);

  /// Bumped whenever the loaded pages change, so a screen can rebuild its
  /// page list without selecting a collection that is mutated in place.
  int _loadedRevision = 0;
  int get loadedRevision => _loadedRevision;

  int _total = 0;

  /// Pages in the group. Starts as the seed's length and is corrected by the
  /// first window; a PageView keeps its page as its itemCount grows.
  int get totalCount => _total;

  int _currentIndex = 0;

  /// Which page is showing. Only meaningful while [status] is ready.
  int get currentIndex => _currentIndex;

  /// Moves the window's anchor off the current page. Removing that page (a
  /// move to another group or deletion) would otherwise leave the live query
  /// anchored on a row that no longer exists.
  void anchorBesideCurrent() {
    final neighbour = _loaded[_currentIndex + 1] ?? _loaded[_currentIndex - 1];

    if (neighbour != null) {
      _watchAround(neighbour.id);
    }
  }

  /// Null when the page at [index] is outside the window.
  ScannedDocumentModel? docAt(int index) => _loaded[index];

  /// Null only after a jump past the window, until it loads.
  ScannedDocumentModel? get currentDoc => _loaded[_currentIndex];

  String? get currentAbsolutePath {
    final doc = currentDoc;

    return doc == null ? null : absolutePathFor(doc);
  }

  PageZoom _zoom = PageZoom.fitted;
  PageZoom get zoom => _zoom;

  StreamSubscription<({List<ScannedDocumentModel> docs, int start, int total})>?
  _windowSub;

  /// The page the window is centred on.
  String? _anchorId;

  /// Tags each subscription so a late emission from a replaced one is
  /// dropped.
  int _windowGeneration = 0;

  bool _disposed = false;

  /// Resolves a document's stored relative path to its absolute file path.
  String absolutePathFor(ScannedDocumentModel doc) =>
      _storageService.resolveAbsolutePath(doc.relativePath);

  /// Resolves a document's transcription file to its absolute file path.
  String transcriptionAbsolutePathFor(ScannedDocumentModel doc, String ext) =>
      _storageService.resolveAbsolutePath(
        GroupStorageLayout.buildTranscriptionRelativePath(
          doc.groupId,
          doc.id,
          ext,
        ),
      );

  /// Starts watching around the opening page. Seeded from the grid, the
  /// viewer is already ready and the first window only refines it. From a
  /// deep link, the first window decides whether the page exists.
  Future<void> initialize() async {
    switch (_status) {
      case ItemsStatus.failed:
        return;
      case ItemsStatus.ready || ItemsStatus.loading:
        _watchAround(_docId);
    }
  }

  ScannedDocumentModel? getById(String docId) {
    return loaded.values.where((d) => d.id == docId).firstOrNull;
  }

  void showPage(int index) {
    if (index < 0 || index >= _total || index == _currentIndex) {
      return;
    }

    _currentIndex = index;
    // Pages only turn while fitted, and a newly shown page starts fitted.
    _zoom = PageZoom.fitted;

    final doc = _loaded[index];
    if (doc != null) {
      // Slides the window. The old pages stay until the new window arrives,
      // so swiping never flashes a placeholder for pages just passed.
      _watchAround(doc.id);
    }

    notifyListeners();
  }

  /// Syncs the active page when navigated via deep link or child route change
  /// inside the viewer shell. Only finds pages inside the window.
  void showDocById(String docId) {
    for (final entry in _loaded.entries) {
      if (entry.value.id == docId) {
        showPage(entry.key);
        return;
      }
    }
  }

  void setZoom(PageZoom zoom) {
    if (zoom == _zoom) {
      return;
    }

    _zoom = zoom;

    notifyListeners();
  }

  /// Places the grid's pages at indices 0..n and starts at [_docId]. Does
  /// not notify: the constructor has no listeners yet. If the page asked
  /// for is not among them, the viewer stays loading and the first window
  /// decides, like a deep link.
  void _seed(List<ScannedDocumentModel> docs) {
    final index = docs.indexWhere((doc) => doc.id == _docId);

    if (index < 0) {
      return;
    }

    for (var i = 0; i < docs.length; i++) {
      _loaded[i] = docs[i];
    }
    _total = docs.length;
    _currentIndex = index;
    _status = ItemsStatus.ready;
  }

  void _watchAround(String anchorId) {
    if (_anchorId == anchorId) {
      return;
    }

    _anchorId = anchorId;
    unawaited(_windowSub?.cancel());

    final generation = ++_windowGeneration;
    _windowSub = _readRepository
        .watchPageWindow(
          _groupId,
          anchorId,
          // The window includes the anchor itself on the "before" side.
          before: _windowRadius + 1,
          after: _windowRadius,
        )
        .listen(
          (window) => _onWindow(window, generation),
          onError: (Object err) => _onWindowError(err, generation),
        );
  }

  void _onWindow(
    ({List<ScannedDocumentModel> docs, int start, int total}) window,
    int generation,
  ) {
    if (_disposed || generation != _windowGeneration) {
      return;
    }

    // The page on screen, by id. A seeded viewer holds the grid's order,
    // which need not match the window's, so the index alone can point at a
    // different page once the window replaces the seed.
    final shownId = _loaded[_currentIndex]?.id;

    if (_status == ItemsStatus.loading) {
      // Deep link: the window must contain the page that was asked for.
      final index = window.docs.indexWhere((doc) => doc.id == _docId);

      if (index < 0) {
        _status = ItemsStatus.failed;
        notifyListeners();
        return;
      }

      _currentIndex = window.start + index;
      _status = ItemsStatus.ready;
    }

    _loaded
      ..clear()
      ..addAll({
        for (var i = 0; i < window.docs.length; i++)
          window.start + i: window.docs[i],
      });
    _total = window.total;

    if (shownId != null) {
      final shownIndex = window.docs.indexWhere((doc) => doc.id == shownId);

      if (shownIndex >= 0) {
        _currentIndex = window.start + shownIndex;
      }
    }

    // Pages deleted elsewhere can leave the index past the end.
    if (_total > 0 && _currentIndex >= _total) {
      _currentIndex = _total - 1;
    }

    _loadedRevision++;
    notifyListeners();
  }

  void _onWindowError(Object err, int generation) {
    logger.error('Failed to watch pages of group $_groupId: $err');

    if (_disposed || generation != _windowGeneration) {
      return;
    }

    // A seeded viewer keeps what it has; only a first load can fail.
    if (_status == ItemsStatus.loading) {
      _status = ItemsStatus.failed;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_windowSub?.cancel());
    super.dispose();
  }
}
