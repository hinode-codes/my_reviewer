import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

/// [answered] is question-level (for daily goal, streak, and heatmap).
/// [correct], [incorrect], and [skipped] are granular (per blank for
/// fill-in-the-blank submissions; 1 skipped for zero-input skips).
typedef DayActivity = ({
  String day,
  int answered,
  int correct,
  int incorrect,
  int skipped,
  int timeMs,
});

/// [answered] is question-level; compute accuracy from
/// `correct / (correct + incorrect)` rather than `correct / answered`.
typedef CategoryAccuracy = ({
  String? categoryId,
  String? categoryName,
  int answered,
  int correct,
  int incorrect,
  int skipped,
});

typedef MissedQuestion = ({String questionId, String prompt, int missCount});

/// [answered] is question-level; [correct], [incorrect], and [skipped] are
/// granular.
typedef AttemptDaySummary = ({
  AttemptsDbModelData attempt,
  DecksDbModelData? deck,
  int answered,
  int correct,
  int incorrect,
  int skipped,
  int timeMs,
});

typedef NewOption = ({String label, OptionRole role, String? blankLabel});

typedef DeckListItem = ({
  DecksDbModelData deck,
  DeckCoversDbModelData? cover,
  int questionCount,
  DateTime? lastAttemptAt,
});
