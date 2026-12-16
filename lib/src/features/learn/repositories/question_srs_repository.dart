import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/question_srs_dao.dart';
import 'package:my_reviewer/src/features/learn/models/question_srs_state.dart';
import 'package:my_reviewer/src/features/settings/models/srs_settings.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

class QuestionSrsRepository {
  QuestionSrsRepository(this._srsDao, this._settingsService);

  final QuestionSrsDao _srsDao;
  final AppSettingsService _settingsService;

  SrsSettings get currentSettings => _settingsService.srsSettings;

  Future<int> recalculateAllForSettings({
    required SrsSettings previous,
    required SrsSettings updated,
  }) {
    return _srsDao.inTransaction(() async {
      final rows = await _srsDao.getAll();
      if (rows.isEmpty) return 0;

      final easeDelta =
          updated.startingEaseFactor - previous.startingEaseFactor;
      final modifierRatio = previous.intervalModifierPercent <= 0
          ? 1.0
          : updated.intervalModifierPercent / previous.intervalModifierPercent;
      final upperEaseBound =
          updated.startingEaseFactor > SrsSettings.maxStartingEaseFactor
          ? updated.startingEaseFactor
          : SrsSettings.maxStartingEaseFactor;

      final updates = <QuestionSrsDbModelCompanion>[];

      for (final row in rows) {
        final nextEase = (row.easeFactor + easeDelta).clamp(
          SrsSettings.minStartingEaseFactor,
          upperEaseBound,
        );

        // Unreviewed card: align initial ease factor only.
        if (row.repetitions == 0 && row.lastReviewedAt == null) {
          updates.add(
            QuestionSrsDbModelCompanion(
              questionId: Value(row.questionId),
              easeFactor: Value(updated.startingEaseFactor),
            ),
          );
          continue;
        }

        final oldIntervalMinutes = row.intervalMinutes;

        // Intra-day learning step (< 1 day): preserve sub-day step, update ease.
        if (oldIntervalMinutes < Duration.minutesPerDay) {
          updates.add(
            QuestionSrsDbModelCompanion(
              questionId: Value(row.questionId),
              easeFactor: Value(nextEase),
            ),
          );
          continue;
        }

        final anchor =
            row.lastReviewedAt ??
            row.dueAt.subtract(Duration(minutes: oldIntervalMinutes));

        final int nextIntervalMinutes;
        if (oldIntervalMinutes == previous.graduatingIntervalMinutes) {
          nextIntervalMinutes = updated.graduatingIntervalMinutes.clamp(
            Duration.minutesPerDay,
            updated.maxIntervalMinutes,
          );
        } else {
          nextIntervalMinutes = (oldIntervalMinutes * modifierRatio)
              .round()
              .clamp(Duration.minutesPerDay, updated.maxIntervalMinutes);
        }

        updates.add(
          QuestionSrsDbModelCompanion(
            questionId: Value(row.questionId),
            easeFactor: Value(nextEase),
            intervalMinutes: Value(nextIntervalMinutes),
            dueAt: Value(anchor.add(Duration(minutes: nextIntervalMinutes))),
          ),
        );
      }

      await _srsDao.batchUpdate(updates);
      return updates.length;
    });
  }

  Future<QuestionSrsState> getOrInitial(String questionId) async {
    final row = await _srsDao.getByQuestionId(questionId);
    return row == null ? QuestionSrsState.initial(questionId) : row.toDomain();
  }

  Future<Map<String, QuestionSrsState>> getByDeckId(String deckId) async {
    final rows = await _srsDao.getByDeckId(deckId);
    return {for (final row in rows) row.questionId: row.toDomain()};
  }

  Future<void> save(QuestionSrsState state) {
    return _srsDao.upsert(
      QuestionSrsDbModelCompanion.insert(
        questionId: state.questionId,
        state: state.state,
        repetitions: Value(state.repetitions),
        intervalMinutes: Value(state.intervalMinutes),
        easeFactor: Value(state.easeFactor),
        lapses: Value(state.lapses),
        dueAt: state.dueAt,
        lastReviewedAt: Value(state.lastReviewedAt),
      ),
    );
  }

  Stream<Map<String, int>> watchDueCountsByDeck() =>
      _srsDao.watchDueCountsByDeck();
}

extension on QuestionSrsDbModelData {
  QuestionSrsState toDomain() => QuestionSrsState(
    questionId: questionId,
    state: state,
    repetitions: repetitions,
    intervalMinutes: intervalMinutes,
    easeFactor: easeFactor,
    lapses: lapses,
    dueAt: dueAt,
    lastReviewedAt: lastReviewedAt,
  );
}
