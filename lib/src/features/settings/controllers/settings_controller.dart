import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// Controller managing user-configurable application settings.
class SettingsController extends ChangeNotifier {
  SettingsController();

  late final AppSettingsService _settingsService;

  bool _wifiOnly = true;

  bool _disposed = false;

  bool get wifiOnly => _wifiOnly;

  Future<void> initialize() async {
    _settingsService = await getIt.getAsync();

    _wifiOnly = await _settingsService.isWifiOnlyDownloads();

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

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}
