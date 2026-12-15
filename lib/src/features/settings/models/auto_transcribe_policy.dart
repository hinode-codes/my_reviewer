/// Whether newly saved documents are transcribed automatically.
///
/// Stored by [name] in preferences, so adding an option later (for example
/// "only while charging") needs no migration.
enum AutoTranscribePolicy {
  /// Queue OCR jobs as soon as a scanned group is saved.
  enabled,

  /// Save the documents only; transcription must be started by the user.
  disabled;

  /// Used when nothing is stored yet or the stored value is unknown. Matches
  /// the behaviour before this setting existed (always transcribe).
  static const AutoTranscribePolicy fallback = AutoTranscribePolicy.disabled;

  /// Value shown by a switch control.
  bool get isSwitchedOn => this == AutoTranscribePolicy.enabled;

  /// Policy for a switch control's new value.
  static AutoTranscribePolicy fromSwitch({required bool isAutoTranscribeOn}) =>
      isAutoTranscribeOn ? AutoTranscribePolicy.enabled : AutoTranscribePolicy.disabled;
}
