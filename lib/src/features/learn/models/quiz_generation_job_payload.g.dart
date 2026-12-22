// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_generation_job_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizGenerationJobPayload _$QuizGenerationJobPayloadFromJson(
  Map<String, dynamic> json,
) => QuizGenerationJobPayload(
  docIds:
      (json['docIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  tempImagePaths:
      (json['tempImagePaths'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  saveScannedDocuments: json['saveScannedDocuments'] as bool? ?? false,
  sourceGroupId: json['sourceGroupId'] as String?,
  sourceText: json['sourceText'] as String?,
  preferTranscriptions: json['preferTranscriptions'] as bool? ?? true,
  questionCount: (json['questionCount'] as num?)?.toInt() ?? 10,
  allowedKinds:
      (json['allowedKinds'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$QuestionKindEnumMap, e))
          .toList() ??
      const [QuestionKind.multipleChoice, QuestionKind.trueFalse],
  difficulty: $enumDecodeNullable(
    _$QuestionDifficultyEnumMap,
    json['difficulty'],
  ),
  deckName: json['deckName'] as String?,
  deckDescription: json['deckDescription'] as String?,
  targetDeckId: json['targetDeckId'] as String?,
  categoryName: json['categoryName'] as String?,
  customInstructions: json['customInstructions'] as String?,
);

Map<String, dynamic> _$QuizGenerationJobPayloadToJson(
  QuizGenerationJobPayload instance,
) => <String, dynamic>{
  'docIds': instance.docIds,
  'tempImagePaths': instance.tempImagePaths,
  'saveScannedDocuments': instance.saveScannedDocuments,
  'sourceGroupId': ?instance.sourceGroupId,
  'sourceText': ?instance.sourceText,
  'preferTranscriptions': instance.preferTranscriptions,
  'questionCount': instance.questionCount,
  'allowedKinds': instance.allowedKinds
      .map((e) => _$QuestionKindEnumMap[e]!)
      .toList(),
  'difficulty': ?_$QuestionDifficultyEnumMap[instance.difficulty],
  'deckName': ?instance.deckName,
  'deckDescription': ?instance.deckDescription,
  'targetDeckId': ?instance.targetDeckId,
  'categoryName': ?instance.categoryName,
  'customInstructions': ?instance.customInstructions,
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

QuizGenerationJobResult _$QuizGenerationJobResultFromJson(
  Map<String, dynamic> json,
) => QuizGenerationJobResult(
  deckId: json['deckId'] as String?,
  deckName: json['deckName'] as String?,
  questionsCreated: (json['questionsCreated'] as num).toInt(),
  questionsDeduplicated: (json['questionsDeduplicated'] as num).toInt(),
  questionIds: (json['questionIds'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  savedDocuments: json['savedDocuments'] as bool? ?? false,
  savedGroupId: json['savedGroupId'] as String?,
  savedGroupName: json['savedGroupName'] as String?,
  saveDocumentsError: json['saveDocumentsError'] as String?,
);

Map<String, dynamic> _$QuizGenerationJobResultToJson(
  QuizGenerationJobResult instance,
) => <String, dynamic>{
  'deckId': ?instance.deckId,
  'deckName': ?instance.deckName,
  'questionsCreated': instance.questionsCreated,
  'questionsDeduplicated': instance.questionsDeduplicated,
  'questionIds': instance.questionIds,
  'savedDocuments': instance.savedDocuments,
  'savedGroupId': ?instance.savedGroupId,
  'savedGroupName': ?instance.savedGroupName,
  'saveDocumentsError': ?instance.saveDocumentsError,
};
