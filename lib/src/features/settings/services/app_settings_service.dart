import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized singleton service managing user preferences and credentials.
///
/// Non-sensitive preferences are persisted via [SharedPreferencesAsync], while
/// sensitive credentials (such as API/model tokens) are stored in
/// [FlutterSecureStorage].
class AppSettingsService {
  AppSettingsService({
    SharedPreferencesAsync? prefs,
    FlutterSecureStorage? secureStorage,
  }) : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _autoTranscribePolicyKey = 'auto_transcribe_policy';

  AutoTranscribePolicy _autoTranscribePolicy = AutoTranscribePolicy.fallback;
  AutoTranscribePolicy get autoTranscribePolicy => _autoTranscribePolicy;

  Future<void> initialize() async {
    final stored = await _prefs.getString(_autoTranscribePolicyKey);

    _autoTranscribePolicy = AutoTranscribePolicy.values.firstWhere(
      (policy) => policy.name == stored,
      orElse: () => AutoTranscribePolicy.fallback,
    );
  }

  Future<void> setAutoTranscribePolicy(AutoTranscribePolicy policy) async {
    _autoTranscribePolicy = policy;
    _prefs.setString(_autoTranscribePolicyKey, policy.name);
  }
}
