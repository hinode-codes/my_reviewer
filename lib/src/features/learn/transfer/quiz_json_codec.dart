// lib/src/features/learn/transfer/quiz_json_codec.dart
import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';
import 'package:my_reviewer/src/features/learn/models/question_constraints.dart';
import 'package:my_reviewer/src/features/learn/models/question_dedupe_key.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_dtos.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';

class QuizJsonSerializer {
  const QuizJsonSerializer();

  String encodeDeck(
    QuizDeck deck,
    List<QuizQuestion> questions, {
    Map<String, String> categoryNamesById = const {},
    DateTime? exportedAt,
    bool pretty = true,
  }) {
    return encodeBundle(
      decks: [(deck: deck, questions: questions)],
      categoryNamesById: categoryNamesById,
      exportedAt: exportedAt,
      pretty: pretty,
    );
  }

  String encodeQuestions(
    List<QuizQuestion> questions, {
    Map<String, String> categoryNamesById = const {},
    DateTime? exportedAt,
    bool pretty = true,
  }) {
    return encodeBundle(
      standaloneQuestions: questions,
      categoryNamesById: categoryNamesById,
      exportedAt: exportedAt,
      pretty: pretty,
    );
  }

  String encodeBundle({
    List<({QuizDeck deck, List<QuizQuestion> questions})> decks = const [],
    List<QuizQuestion> standaloneQuestions = const [],
    Map<String, String> categoryNamesById = const {},
    DateTime? exportedAt,
    bool pretty = true,
  }) {
    final dto = QuizBundleDto(
      exportedAt: (exportedAt ?? DateTime.now()).toUtc(),
      decks: [
        for (final entry in decks)
          QuizDeckDto.fromDomain(
            entry.deck,
            entry.questions,
            categoryNamesById: categoryNamesById,
          ),
      ],
      questions: [
        for (final q in standaloneQuestions)
          QuizQuestionDto.fromDomain(q, categoryNamesById: categoryNamesById),
      ],
    );

    final encoder = pretty
        ? const JsonEncoder.withIndent('  ')
        : const JsonEncoder();
    return encoder.convert(dto.toJson());
  }
}

class QuizJsonParser {
  const QuizJsonParser();

  QuizImportParseResult parse(String rawJson, {bool strict = true}) {
    final issues = <QuizImportIssue>[];

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      return QuizImportParseResult(
        issues: [
          QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$',
            message: 'Invalid JSON syntax: ${e.message}',
          ),
        ],
      );
    }

    if (decoded is List) {
      final questions = _parseQuestionList(
        decoded,
        path: r'$',
        issues: issues,
        strict: strict,
      );
      return _finalize(
        decks: const [],
        questions: questions,
        issues: issues,
        strict: strict,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      return const QuizImportParseResult(
        issues: [
          QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$',
            message:
                'Root JSON value must be an object or a list of questions.',
          ),
        ],
      );
    }

    // Single-deck shorthand: `{ "name": "...", "questions": [...] }`
    final isSingleDeckShorthand =
        !decoded.containsKey('format') &&
        !decoded.containsKey('decks') &&
        decoded.containsKey('name') &&
        decoded.containsKey('questions');

    if (isSingleDeckShorthand) {
      final deck = _parseDeck(
        decoded,
        path: r'$',
        issues: issues,
        strict: strict,
      );
      return _finalize(
        decks: deck == null ? const [] : [deck],
        questions: const [],
        issues: issues,
        strict: strict,
      );
    }

    // Validate bundle header via QuizBundleDto without deserializing nested
    // lists yet so individual item errors report exact paths and support
    // `strict: false`.
    final headerMap = <String, dynamic>{
      if (decoded.containsKey('format')) 'format': decoded['format'],
      if (decoded.containsKey('version')) 'version': decoded['version'],
      if (decoded.containsKey('exportedAt'))
        'exportedAt': decoded['exportedAt'],
    };

    try {
      final header = QuizBundleDto.fromJson(headerMap);
      if (header.format != QuizJsonSchema.formatId) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$.format',
            message:
                'Unsupported format "${header.format}". Expected "${QuizJsonSchema.formatId}".',
          ),
        );
      }
      if (header.version < 1 ||
          header.version > QuizJsonSchema.currentVersion) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$.version',
            message:
                'Unsupported schema version ${header.version} (expected 1..${QuizJsonSchema.currentVersion}).',
          ),
        );
      }
    } on CheckedFromJsonException catch (e) {
      issues.add(
        _issueFromCheckedException(e, r'$', ImportIssueSeverity.error),
      );
    }

    final hasDecksField = decoded.containsKey('decks');
    final hasQuestionsField = decoded.containsKey('questions');

    if (!hasDecksField && !hasQuestionsField) {
      issues.add(
        const QuizImportIssue(
          severity: ImportIssueSeverity.error,
          path: r'$',
          message: 'JSON object must contain "decks" and/or "questions".',
        ),
      );
      return QuizImportParseResult(issues: issues);
    }

    final decks = <ImportedDeckItem>[];
    final rawDecks = decoded['decks'];
    if (hasDecksField && rawDecks != null) {
      if (rawDecks is! List) {
        issues.add(
          const QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$.decks',
            message: '"decks" must be a JSON array.',
          ),
        );
      } else {
        for (var i = 0; i < rawDecks.length; i++) {
          final entry = rawDecks[i];
          final deckPath = '\$.decks[$i]';
          if (entry is! Map<String, dynamic>) {
            issues.add(
              QuizImportIssue(
                severity: strict
                    ? ImportIssueSeverity.error
                    : ImportIssueSeverity.warning,
                path: deckPath,
                message: 'Each deck entry must be a JSON object.',
              ),
            );
            continue;
          }
          final parsedDeck = _parseDeck(
            entry,
            path: deckPath,
            issues: issues,
            strict: strict,
          );
          if (parsedDeck != null) {
            decks.add(parsedDeck);
          }
        }
      }
    }

    var standaloneQuestions = const <ImportedQuestionItem>[];
    final rawQuestions = decoded['questions'];
    if (hasQuestionsField && rawQuestions != null) {
      if (rawQuestions is! List) {
        issues.add(
          const QuizImportIssue(
            severity: ImportIssueSeverity.error,
            path: r'$.questions',
            message: '"questions" must be a JSON array.',
          ),
        );
      } else {
        standaloneQuestions = _parseQuestionList(
          rawQuestions,
          path: r'$.questions',
          issues: issues,
          strict: strict,
        );
      }
    }

    return _finalize(
      decks: decks,
      questions: standaloneQuestions,
      issues: issues,
      strict: strict,
    );
  }

  QuizImportParseResult _finalize({
    required List<ImportedDeckItem> decks,
    required List<ImportedQuestionItem> questions,
    required List<QuizImportIssue> issues,
    required bool strict,
  }) {
    final bundle = QuizImportBundle(decks: decks, questions: questions);
    if (bundle.isEmpty && !issues.any((i) => i.isError)) {
      issues.add(
        const QuizImportIssue(
          severity: ImportIssueSeverity.error,
          path: r'$',
          message: 'Import contains no decks or questions.',
        ),
      );
    }

    if (strict && issues.any((i) => i.isError)) {
      return QuizImportParseResult(issues: issues);
    }
    if (bundle.isEmpty) {
      return QuizImportParseResult(issues: issues);
    }
    return QuizImportParseResult(bundle: bundle, issues: issues);
  }

  ImportedDeckItem? _parseDeck(
    Map<String, dynamic> map, {
    required String path,
    required List<QuizImportIssue> issues,
    required bool strict,
  }) {
    final severity = strict
        ? ImportIssueSeverity.error
        : ImportIssueSeverity.warning;

    // Validate deck metadata via QuizDeckDto (passing empty questions list so
    // questions are validated item-by-item below).
    final deckHeaderMap = <String, dynamic>{
      ...map,
      'questions': const <Object?>[],
    };

    final QuizDeckDto dto;
    try {
      dto = QuizDeckDto.fromJson(deckHeaderMap);
    } on CheckedFromJsonException catch (e) {
      issues.add(_issueFromCheckedException(e, path, severity));
      return null;
    }

    var valid = true;
    final name = dto.name.trim();
    if (name.isEmpty) {
      issues.add(
        QuizImportIssue(
          severity: severity,
          path: '$path.name',
          message: 'Deck name cannot be empty.',
        ),
      );
      valid = false;
    }

    DeckCover? cover;
    final coverDto = dto.cover;
    if (coverDto != null) {
      if (coverDto.kind == DeckCoverKind.image) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.warning,
            path: '$path.cover.kind',
            message:
                'Image covers are not portable across imports; cover skipped.',
          ),
        );
      } else if (coverDto.reference.trim().isEmpty) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.warning,
            path: '$path.cover.reference',
            message: 'Empty cover icon reference; cover skipped.',
          ),
        );
      } else {
        cover = DeckCover(
          kind: coverDto.kind,
          reference: coverDto.reference.trim(),
        );
      }
    }

    final rawQuestions = map['questions'];
    var questions = const <ImportedQuestionItem>[];
    if (rawQuestions is! List) {
      issues.add(
        QuizImportIssue(
          severity: severity,
          path: '$path.questions',
          message: 'Deck "questions" must be a JSON array.',
        ),
      );
      valid = false;
    } else {
      questions = _parseQuestionList(
        rawQuestions,
        path: '$path.questions',
        issues: issues,
        strict: strict,
      );
      if (questions.isEmpty && rawQuestions.isEmpty) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.warning,
            path: '$path.questions',
            message: 'Deck "$name" has no questions.',
          ),
        );
      }
    }

    if (!valid) return null;

    final trimmedDescription = dto.description?.trim();
    return ImportedDeckItem(
      name: name,
      description: (trimmedDescription == null || trimmedDescription.isEmpty)
          ? null
          : trimmedDescription,
      cover: cover,
      questions: questions,
    );
  }

  List<ImportedQuestionItem> _parseQuestionList(
    List<dynamic> rawList, {
    required String path,
    required List<QuizImportIssue> issues,
    required bool strict,
  }) {
    final severity = strict
        ? ImportIssueSeverity.error
        : ImportIssueSeverity.warning;
    final items = <ImportedQuestionItem>[];

    for (var i = 0; i < rawList.length; i++) {
      final entry = rawList[i];
      final itemPath = '$path[$i]';
      if (entry is! Map<String, dynamic>) {
        issues.add(
          QuizImportIssue(
            severity: severity,
            path: itemPath,
            message: 'Each question entry must be a JSON object.',
          ),
        );
        continue;
      }

      final QuizQuestionDto dto;
      try {
        dto = QuizQuestionDto.fromJson(entry);
      } on CheckedFromJsonException catch (e) {
        issues.add(_issueFromCheckedException(e, itemPath, severity));
        continue;
      }

      if (_validateQuestionDto(
        dto,
        path: itemPath,
        issues: issues,
        severity: severity,
      )) {
        items.add(dto.toImportedItem());
      }
    }

    return items;
  }

  bool _validateQuestionDto(
    QuizQuestionDto dto, {
    required String path,
    required List<QuizImportIssue> issues,
    required ImportIssueSeverity severity,
  }) {
    var valid = true;

    if (dto.prompt.trim().isEmpty) {
      issues.add(
        QuizImportIssue(
          severity: severity,
          path: '$path.prompt',
          message: 'Question prompt cannot be empty.',
        ),
      );
      valid = false;
    }

    final allowDuplicateLabels = dto.kind == QuestionKind.fillInTheBlank;
    final seenLabels = <String>{};
    for (var i = 0; i < dto.options.length; i++) {
      final opt = dto.options[i];
      final optPath = '$path.options[$i].label';
      if (opt.label.trim().isEmpty) {
        issues.add(
          QuizImportIssue(
            severity: severity,
            path: optPath,
            message: 'Option label cannot be empty.',
          ),
        );
        valid = false;
      } else if (!allowDuplicateLabels) {
        final normalized = QuestionDedupeKey.normalizeText(opt.label);
        if (!seenLabels.add(normalized)) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: optPath,
              message: 'Duplicate option label "${opt.label.trim()}".',
            ),
          );
          valid = false;
        }
      }

      if (dto.kind != QuestionKind.fillInTheBlank &&
          opt.blankLabel != null &&
          opt.blankLabel!.trim().isNotEmpty) {
        issues.add(
          QuizImportIssue(
            severity: ImportIssueSeverity.warning,
            path: '$path.options[$i].blankLabel',
            message: '"blankLabel" is only used for fillInTheBlank questions and will be ignored.',
          ),
        );
      }
    }

    final correctCount = dto.options.where((o) => o.isCorrect).length;

    switch (dto.kind) {
      case QuestionKind.multipleChoice:
        if (dto.options.length <
            QuestionConstraints.minMultipleChoiceOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'Multiple-choice questions must have at least '
                  '${QuestionConstraints.minMultipleChoiceOptionCount} options '
                  '(got ${dto.options.length}).',
            ),
          );
          valid = false;
        }
        if (correctCount != QuestionConstraints.correctOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message: correctCount == 0
                  ? 'Multiple-choice question must have exactly '
                        '${QuestionConstraints.correctOptionCount} correct option (got 0).'
                  : 'Multiple-choice question must have only '
                        '${QuestionConstraints.correctOptionCount} correct option (got $correctCount).',
            ),
          );
          valid = false;
        }
      case QuestionKind.trueFalse:
        if (dto.options.length != QuestionConstraints.trueFalseOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'True/false questions must have exactly '
                  '${QuestionConstraints.trueFalseOptionCount} options '
                  '(got ${dto.options.length}).',
            ),
          );
          valid = false;
        }
        if (correctCount != QuestionConstraints.correctOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message: correctCount == 0
                  ? 'True/false question must have exactly '
                        '${QuestionConstraints.correctOptionCount} correct option (got 0).'
                  : 'True/false question must have only '
                        '${QuestionConstraints.correctOptionCount} correct option (got $correctCount).',
            ),
          );
          valid = false;
        }
      case QuestionKind.identification:
        if (dto.options.length !=
            QuestionConstraints.identificationOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'Identification questions must have exactly '
                  '${QuestionConstraints.identificationOptionCount} option and no distractors '
                  '(got ${dto.options.length}).',
            ),
          );
          valid = false;
        }
        if (correctCount != QuestionConstraints.correctOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'Identification question must have exactly '
                  '${QuestionConstraints.correctOptionCount} correct option '
                  '(got $correctCount).',
            ),
          );
          valid = false;
        }
      case QuestionKind.fillInTheBlank:
        if (dto.options.length <
            QuestionConstraints.minFillInTheBlankOptionCount) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'Fill-in-the-blank questions must have at least '
                  '${QuestionConstraints.minFillInTheBlankOptionCount} blank '
                  '(got ${dto.options.length}).',
            ),
          );
          valid = false;
        } else if (correctCount != dto.options.length) {
          issues.add(
            QuizImportIssue(
              severity: severity,
              path: '$path.options',
              message:
                  'Fill-in-the-blank questions cannot include distractors; '
                  'all ${dto.options.length} option(s) must have "isCorrect": true '
                  '(got $correctCount).',
            ),
          );
          valid = false;
        }
    }

    return valid;
  }

  QuizImportIssue _issueFromCheckedException(
    CheckedFromJsonException e,
    String basePath,
    ImportIssueSeverity severity,
  ) {
    final fieldPath = e.key != null ? '$basePath.${e.key}' : basePath;
    return QuizImportIssue(
      severity: severity,
      path: fieldPath,
      message: e.message ?? 'Invalid field value.',
    );
  }
}
