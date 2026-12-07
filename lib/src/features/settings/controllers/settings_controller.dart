import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// Controller managing user-configurable application settings.
class SettingsController extends ChangeNotifier {
  SettingsController();

  late final AppSettingsService _settingsService;

  bool _wifiOnly = true;

  AutoTranscribePolicy _autoTranscribe = AutoTranscribePolicy.fallback;

  bool _disposed = false;

  bool get wifiOnly => _wifiOnly;

  AutoTranscribePolicy get autoTranscribe => _autoTranscribe;

  Future<void> initialize() async {
    _settingsService = await getIt.getAsync();

    _wifiOnly = await _settingsService.isWifiOnlyDownloads();
    _autoTranscribe = await _settingsService.getAutoTranscribePolicy();

    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> setWifiOnly(bool value) async {
    if (_wifiOnly == value) {
      return;
    }

    _wifiOnly = value;

    if (!_disposed) {
      notifyListeners();
    }

    await _settingsService.setWifiOnlyDownloads(value);
  }

  Future<void> setAutoTranscribe(AutoTranscribePolicy value) async {
    if (_autoTranscribe == value) {
      return;
    }

    _autoTranscribe = value;

    if (!_disposed) {
      notifyListeners();
    }

    await _settingsService.setAutoTranscribePolicy(value);
  }

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}
