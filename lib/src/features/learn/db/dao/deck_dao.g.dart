// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deck_dao.dart';

// ignore_for_file: type=lint
mixin _$DeckDaoMixin on DatabaseAccessor<AppDatabase> {
  $DecksDbModelTable get decksDbModel => attachedDatabase.decksDbModel;
  $DeckCoversDbModelTable get deckCoversDbModel =>
      attachedDatabase.deckCoversDbModel;
  $QuizCategoriesDbModelTable get quizCategoriesDbModel =>
      attachedDatabase.quizCategoriesDbModel;
  $FoldersDbModelTable get foldersDbModel => attachedDatabase.foldersDbModel;
  $ScannedDocumentGroupsDbModelTable get scannedDocumentGroupsDbModel =>
      attachedDatabase.scannedDocumentGroupsDbModel;
  $ScannedDocumentsDbModelTable get scannedDocumentsDbModel =>
      attachedDatabase.scannedDocumentsDbModel;
  $QuestionsDbModelTable get questionsDbModel =>
      attachedDatabase.questionsDbModel;
  $DeckQuestionsDbModelTable get deckQuestionsDbModel =>
      attachedDatabase.deckQuestionsDbModel;
  $AttemptsDbModelTable get attemptsDbModel => attachedDatabase.attemptsDbModel;
  $DeckSourceDocumentsDbModelTable get deckSourceDocumentsDbModel =>
      attachedDatabase.deckSourceDocumentsDbModel;
  DeckDaoManager get managers => DeckDaoManager(this);
}

class DeckDaoManager {
  final _$DeckDaoMixin _db;
  DeckDaoManager(this._db);
  $$DecksDbModelTableTableManager get decksDbModel =>
      $$DecksDbModelTableTableManager(_db.attachedDatabase, _db.decksDbModel);
  $$DeckCoversDbModelTableTableManager get deckCoversDbModel =>
      $$DeckCoversDbModelTableTableManager(
        _db.attachedDatabase,
        _db.deckCoversDbModel,
      );
  $$QuizCategoriesDbModelTableTableManager get quizCategoriesDbModel =>
      $$QuizCategoriesDbModelTableTableManager(
        _db.attachedDatabase,
        _db.quizCategoriesDbModel,
      );
  $$FoldersDbModelTableTableManager get foldersDbModel =>
      $$FoldersDbModelTableTableManager(
        _db.attachedDatabase,
        _db.foldersDbModel,
      );
  $$ScannedDocumentGroupsDbModelTableTableManager
  get scannedDocumentGroupsDbModel =>
      $$ScannedDocumentGroupsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.scannedDocumentGroupsDbModel,
      );
  $$ScannedDocumentsDbModelTableTableManager get scannedDocumentsDbModel =>
      $$ScannedDocumentsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.scannedDocumentsDbModel,
      );
  $$QuestionsDbModelTableTableManager get questionsDbModel =>
      $$QuestionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.questionsDbModel,
      );
  $$DeckQuestionsDbModelTableTableManager get deckQuestionsDbModel =>
      $$DeckQuestionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.deckQuestionsDbModel,
      );
  $$AttemptsDbModelTableTableManager get attemptsDbModel =>
      $$AttemptsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.attemptsDbModel,
      );
  $$DeckSourceDocumentsDbModelTableTableManager
  get deckSourceDocumentsDbModel =>
      $$DeckSourceDocumentsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.deckSourceDocumentsDbModel,
      );
}
