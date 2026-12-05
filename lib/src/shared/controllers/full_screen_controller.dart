import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FullScreenController extends ChangeNotifier {
  bool _isFullScreen = false;
  bool get isFullScreen => _isFullScreen;

  void setFullScreen(bool enabled) {
    if (_isFullScreen == enabled) {
      return;
    }

    _isFullScreen = enabled;
    _applySystemUi(enabled);
    notifyListeners();
  }

  /// Safe to call from a widget's dispose() without triggering
  /// notifyListeners() during widget tree teardown.
  void resetSilently() {
    if (!_isFullScreen) return;
    _isFullScreen = false;
    _applySystemUi(false);
  }

  void _applySystemUi(bool fullScreen) {
    if (fullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.restoreSystemUIOverlays();
    }
  }

  void enter() => setFullScreen(true);
  void exit() => setFullScreen(false);
  void toggle() => setFullScreen(!_isFullScreen);

  @override
  void dispose() {
    if (_isFullScreen) {
      _applySystemUi(false);
    }
    super.dispose();
  }
}
