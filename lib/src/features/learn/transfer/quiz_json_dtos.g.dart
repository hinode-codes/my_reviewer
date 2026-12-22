// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_json_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizBundleDto _$QuizBundleDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuizBundleDto', json, ($checkedConvert) {
      final val = QuizBundleDto(
        format: $checkedConvert(
          'format',
          (v) => v as String? ?? QuizJsonSchema.formatId,
        ),
        version: $checkedConvert(
          'version',
          (v) => (v as num?)?.toInt() ?? QuizJsonSchema.currentVersion,
        ),
        exportedAt: $checkedConvert(
          'exportedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        decks: $checkedConvert(
          'decks',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => QuizDeckDto.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const [],
        ),
        questions: $checkedConvert(
          'questions',
          (v) =>
              (v as List<dynamic>?)
                  ?.map(
                    (e) => QuizQuestionDto.fromJson(e as Map<String, dynamic>),
                  )
                  .toList() ??
              const [],
        ),
      );
      return val;
    });

Map<String, dynamic> _$QuizBundleDtoToJson(QuizBundleDto instance) =>
    <String, dynamic>{
      'format': instance.format,
      'version': instance.version,
      'exportedAt': ?instance.exportedAt?.toIso8601String(),
      'decks': instance.decks.map((e) => e.toJson()).toList(),
      'questions': instance.questions.map((e) => e.toJson()).toList(),
    };

QuizDeckDto _$QuizDeckDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('QuizDeckDto', json, ($checkedConvert) {
  final val = QuizDeckDto(
    name: $checkedConvert('name', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String?),
    cover: $checkedConvert(
      'cover',
      (v) =>
          v == null ? null : DeckCoverDto.fromJson(v as Map<String, dynamic>),
    ),
    questions: $checkedConvert(
      'questions',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => QuizQuestionDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    ),
  );
  return val;
});

Map<String, dynamic> _$QuizDeckDtoToJson(QuizDeckDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': ?instance.description,
      'cover': ?instance.cover?.toJson(),
      'questions': instance.questions.map((e) => e.toJson()).toList(),
    };

DeckCoverDto _$DeckCoverDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeckCoverDto', json, ($checkedConvert) {
      final val = DeckCoverDto(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$DeckCoverKindEnumMap, v),
        ),
        reference: $checkedConvert('reference', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeckCoverDtoToJson(DeckCoverDto instance) =>
    <String, dynamic>{
      'kind': _$DeckCoverKindEnumMap[instance.kind]!,
      'reference': instance.reference,
    };

const _$DeckCoverKindEnumMap = {
  DeckCoverKind.icon: 'icon',
  DeckCoverKind.image: 'image',
};

QuizQuestionDto _$QuizQuestionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuizQuestionDto', json, ($checkedConvert) {
      final val = QuizQuestionDto(
        kind: $checkedConvert(
          'kind',
          (v) =>
              $enumDecodeNullable(_$QuestionKindEnumMap, v) ??
              QuestionKind.multipleChoice,
        ),
        difficulty: $checkedConvert(
          'difficulty',
          (v) =>
              $enumDecodeNullable(_$QuestionDifficultyEnumMap, v) ??
              QuestionDifficulty.medium,
        ),
        category: $checkedConvert('category', (v) => v as String?),
        prompt: $checkedConvert('prompt', (v) => v as String),
        explanation: $checkedConvert('explanation', (v) => v as String?),
        options: $checkedConvert(
          'options',
          (v) => (v as List<dynamic>)
              .map((e) => QuestionOptionDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$QuizQuestionDtoToJson(QuizQuestionDto instance) =>
    <String, dynamic>{
      'kind': _$QuestionKindEnumMap[instance.kind]!,
      'difficulty': _$QuestionDifficultyEnumMap[instance.difficulty]!,
      'category': ?instance.category,
      'prompt': instance.prompt,
      'explanation': ?instance.explanation,
      'options': instance.options.map((e) => e.toJson()).toList(),
    };

const _$QuestionKindEnumMap = {
  QuestionKind.multipleChoice: 'multipleChoice',
  QuestionKind.trueFalse: 'trueFalse',
  QuestionKind.identification: 'identification',
  QuestionKind.fillInTheBlank: 'fillInTheBlank',
};

const _$QuestionDifficultyEnumMap = {
  QuestionDifficulty.easy: 'easy',
  QuestionDifficulty.medium: 'medium',
  QuestionDifficulty.hard: 'hard',
};

QuestionOptionDto _$QuestionOptionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QuestionOptionDto', json, ($checkedConvert) {
      final val = QuestionOptionDto(
        label: $checkedConvert('label', (v) => v as String),
        isCorrect: $checkedConvert('isCorrect', (v) => v as bool? ?? false),
        blankLabel: $checkedConvert('blankLabel', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$QuestionOptionDtoToJson(QuestionOptionDto instance) =>
    <String, dynamic>{
      'label': instance.label,
      'isCorrect': instance.isCorrect,
      'blankLabel': ?instance.blankLabel,
    };
