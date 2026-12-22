import 'package:my_reviewer/src/features/learn/models/question_dedupe_key.dart';
import 'package:my_reviewer/src/features/learn/ui/question_edit/math_auto_formatter.dart';

abstract final class QuizAnswerMatcher {
  static bool matches(String response, String expected) {
    final normalizedResponse = QuestionDedupeKey.normalizeText(response);
    final normalizedExpected = QuestionDedupeKey.normalizeText(expected);
    if (normalizedResponse.isEmpty || normalizedExpected.isEmpty) {
      return false;
    }
    if (normalizedResponse == normalizedExpected) {
      return true;
    }

    // Run formatAll BEFORE normalizeText so case-sensitive SI units
    // (mL, Hz, Pa, N, IU, mmHg, °C) match _baseUnits.
    final mathResponse = QuestionDedupeKey.normalizeText(
      MathAutoFormatter.formatAll(response, wrapBareNumbers: false),
    );
    final mathExpected = QuestionDedupeKey.normalizeText(
      MathAutoFormatter.formatAll(expected, wrapBareNumbers: false),
    );
    if (mathResponse == mathExpected) {
      return true;
    }

    // Fallback for standalone numbers wrapped in delimiters (e.g., "20" vs "$20$").
    return QuestionDedupeKey.normalizeText(
          MathAutoFormatter.formatAll(response, wrapBareNumbers: true),
        ) ==
        QuestionDedupeKey.normalizeText(
          MathAutoFormatter.formatAll(expected, wrapBareNumbers: true),
        );
  }
}
