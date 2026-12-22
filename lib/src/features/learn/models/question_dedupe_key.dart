// lib/src/features/learn/models/question_dedupe_key.dart
import 'dart:convert';

import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

/// Builds a canonical key from normalized prompt + options so identical
/// questions with shuffled option order (for choice-based kinds) or extra
/// whitespace deduplicate cleanly.
///
/// Fill-in-the-blank questions preserve blank order and include normalized
/// blank labels so swapped or relabeled blanks do not collide.
abstract final class QuestionDedupeKey {
  static final _whitespaceRun = RegExp(r'\s+');

  static String normalizeText(String raw) =>
      raw.trim().toLowerCase().replaceAll(_whitespaceRun, ' ');

  static String build({
    required QuestionKind kind,
    required String prompt,
    required Iterable<NewOption> options,
  }) {
    final normalizedPrompt = normalizeText(prompt);

    return switch (kind) {
      // Keep the legacy format unchanged so existing MCQ / True-False rows
      // continue to match without a backfill migration.
      QuestionKind.multipleChoice || QuestionKind.trueFalse => _buildUnordered(
        normalizedPrompt: normalizedPrompt,
        options: options,
      ),
      // Prefix with kind and JSON-encode so pipes/colons in Markdown tables,
      // blank labels, or typed answers cannot collide, and never overlap
      // with legacy keys.
      QuestionKind.identification => jsonEncode([
        kind.name,
        normalizedPrompt,
        [
          for (final o in options) [o.role.name, normalizeText(o.label)],
        ],
      ]),
      // Preserve position order and blankLabel (null, empty, and whitespace
      // normalize identically to '').
      QuestionKind.fillInTheBlank => jsonEncode([
        kind.name,
        normalizedPrompt,
        [
          for (final (i, o) in options.indexed)
            [
              i,
              o.role.name,
              normalizeText(o.blankLabel ?? ''),
              normalizeText(o.label),
            ],
        ],
      ]),
    };
  }

  static String _buildUnordered({
    required String normalizedPrompt,
    required Iterable<NewOption> options,
  }) {
    final normalizedOptions =
        options.map((o) => '${o.role.name}:${normalizeText(o.label)}').toList()
          ..sort();

    return '$normalizedPrompt||${normalizedOptions.join('|')}';
  }
}
