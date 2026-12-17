import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

@immutable
class SelectableExistingQuestion {
  const SelectableExistingQuestion({
    required this.id,
    required this.prompt,
    required this.difficulty,
    required this.categoryId,
    required this.categoryName,
  });

  final String id;
  final String prompt;
  final QuestionDifficulty difficulty;
  final String? categoryId;
  final String? categoryName;
}
