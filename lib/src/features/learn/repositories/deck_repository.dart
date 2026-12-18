// lib/src/features/learn/repositories/deck_repository.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/deck_dao.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

class DeckRepository {
  DeckRepository(this._deckDao);

  final DeckDao _deckDao;

  Future<QuizDeck?> getById(String id) async {
    final result = await _deckDao.getById(id);
    if (result == null) return null;

    final coverRow = result.cover;
    return result.deck.toDomain().copyWithCover(
      coverRow == null
          ? null
          : DeckCover(kind: coverRow.kind, reference: coverRow.reference),
    );
  }

  Future<Set<String>> getAllSourceDocIds() => _deckDao.getAllSourceDocIds();

  Future<void> addSourceDocuments(String deckId, Iterable<String> docIds) =>
      _deckDao.addSourceDocuments(deckId, docIds);

  Future<Set<String>> getSourceDocIds(String deckId) =>
      _deckDao.getSourceDocIds(deckId);

  Stream<List<DeckSummary>> watchDecks({required int limit}) {
    return _deckDao
        .watchDecks(limit: limit)
        .map((items) => [for (final item in items) item.toDomain()]);
  }

  Future<List<String>> getDeckIdsForQuestion(String questionId) =>
      _deckDao.getDeckIdsForQuestion(questionId);

  Future<List<QuizDeck>> getDecksForQuestion(String questionId) async {
    final deckIds = await getDeckIdsForQuestion(questionId);
    if (deckIds.isEmpty) return const [];

    final decks = await Future.wait(deckIds.map(getById));
    return [for (final deck in decks) ?deck];
  }

  Future<List<({QuizDeck deck, int questionCount})>>
  getDecksWithCountsForQuestion(String questionId) async {
    final items = await _deckDao.getDecksWithCountsForQuestion(questionId);
    return [
      for (final item in items)
        (
          deck: item.deck.toDomain().copyWithCover(
            item.cover == null
                ? null
                : DeckCover(
                    kind: item.cover!.kind,
                    reference: item.cover!.reference,
                  ),
          ),
          questionCount: item.questionCount,
        ),
    ];
  }

  Future<QuizDeck> create({
    required String name,
    String? description,
    required DeckOrigin origin,
    DeckCover? cover,
    List<String> questionIds = const [],
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Deck name cannot be empty');
    }

    final trimmedDescription = description?.trim();
    final id = generateId();

    await _deckDao.insertDeck(
      DecksDbModelCompanion.insert(
        id: Value(id),
        name: trimmedName,
        description: Value(
          (trimmedDescription == null || trimmedDescription.isEmpty)
              ? null
              : trimmedDescription,
        ),
        origin: origin,
      ),
    );

    if (cover != null) {
      await _deckDao.setCover(id, kind: cover.kind, reference: cover.reference);
    }

    if (questionIds.isNotEmpty) {
      await _deckDao.replaceQuestions(id, questionIds);
    }

    final created = await getById(id);
    return created!;
  }

  Future<void> update(
    String id, {
    String? name,
    String? description,
    bool clearDescription = false,
  }) async {
    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Deck name cannot be empty');
    }

    final trimmedDescription = description?.trim();
    await _deckDao.updateDeck(
      id,
      DecksDbModelCompanion(
        name: trimmedName != null ? Value(trimmedName) : const Value.absent(),
        description: clearDescription
            ? const Value(null)
            : trimmedDescription != null
            ? Value(trimmedDescription.isEmpty ? null : trimmedDescription)
            : const Value.absent(),
      ),
    );
  }

  Future<void> setCover(String deckId, DeckCover cover) =>
      _deckDao.setCover(deckId, kind: cover.kind, reference: cover.reference);

  Future<void> clearCover(String deckId) => _deckDao.clearCover(deckId);

  Future<void> replaceQuestions(
    String deckId,
    List<String> orderedQuestionIds,
  ) => _deckDao.replaceQuestions(deckId, orderedQuestionIds);

  Future<void> appendQuestions(String deckId, List<String> questionIds) =>
      _deckDao.appendQuestions(deckId, questionIds);

  Future<void> removeQuestion(String deckId, String questionId) =>
      _deckDao.removeQuestion(deckId, questionId);

  /// Deletes the deck. Existing attempts have their `deckId` set to null so
  /// attempt history and streak days remain intact.
  Future<void> delete(String id) => _deckDao.deleteDeck(id);
}

extension on QuizDeck {
  QuizDeck copyWithCover(DeckCover? newCover) => QuizDeck(
    id: id,
    name: name,
    description: description,
    origin: origin,
    createdAt: createdAt,
    updatedAt: updatedAt,
    cover: newCover,
  );
}
