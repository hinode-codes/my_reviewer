// models/quiz_activity_models.dart
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

typedef DayActivity = ({String day, int answered, int correct, int timeMs});
typedef CategoryAccuracy = ({
  String? categoryId,
  String? categoryName,
  int answered,
  int correct,
});
typedef MissedQuestion = ({String questionId, String prompt, int missCount});
typedef AttemptDaySummary = ({
  AttemptsDbModelData attempt,
  DecksDbModelData? deck,
  int answered,
  int correct,
  int timeMs,
});
typedef NewOption = ({String label, OptionRole role});
typedef DeckListItem = ({
  DecksDbModelData deck,
  DeckCoversDbModelData? cover,
  int questionCount,
  DateTime? lastAttemptAt,
});
