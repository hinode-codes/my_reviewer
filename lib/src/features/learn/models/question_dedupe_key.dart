// lib/src/features/learn/models/question_dedupe_key.dart
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

/// Builds a canonical key from normalized prompt + options so identical
/// questions with shuffled option order or extra whitespace deduplicate cleanly.
abstract final class QuestionDedupeKey {
  static final _whitespaceRun = RegExp(r'\s+');

  static String normalizeText(String raw) =>
      raw.trim().toLowerCase().replaceAll(_whitespaceRun, ' ');

  static String build({
    required String prompt,
    required Iterable<NewOption> options,
  }) {
    final normalizedPrompt = normalizeText(prompt);
    final normalizedOptions =
        options.map((o) => '${o.role.name}:${normalizeText(o.label)}').toList()
          ..sort();

    return '$normalizedPrompt||${normalizedOptions.join('|')}';
  }
}
