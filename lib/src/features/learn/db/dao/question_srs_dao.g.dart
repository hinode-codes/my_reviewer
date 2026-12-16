// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_srs_dao.dart';

// ignore_for_file: type=lint
mixin _$QuestionSrsDaoMixin on DatabaseAccessor<AppDatabase> {
  $QuizCategoriesDbModelTable get quizCategoriesDbModel =>
      attachedDatabase.quizCategoriesDbModel;
  $FoldersDbModelTable get foldersDbModel => attachedDatabase.foldersDbModel;
  $ScannedDocumentGroupsDbModelTable get scannedDocumentGroupsDbModel =>
      attachedDatabase.scannedDocumentGroupsDbModel;
  $ScannedDocumentsDbModelTable get scannedDocumentsDbModel =>
      attachedDatabase.scannedDocumentsDbModel;
  $QuestionsDbModelTable get questionsDbModel =>
      attachedDatabase.questionsDbModel;
  $QuestionSrsDbModelTable get questionSrsDbModel =>
      attachedDatabase.questionSrsDbModel;
  $DecksDbModelTable get decksDbModel => attachedDatabase.decksDbModel;
  $DeckQuestionsDbModelTable get deckQuestionsDbModel =>
      attachedDatabase.deckQuestionsDbModel;
  QuestionSrsDaoManager get managers => QuestionSrsDaoManager(this);
}

class QuestionSrsDaoManager {
  final _$QuestionSrsDaoMixin _db;
  QuestionSrsDaoManager(this._db);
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
  $$QuestionSrsDbModelTableTableManager get questionSrsDbModel =>
      $$QuestionSrsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.questionSrsDbModel,
      );
  $$DecksDbModelTableTableManager get decksDbModel =>
      $$DecksDbModelTableTableManager(_db.attachedDatabase, _db.decksDbModel);
  $$DeckQuestionsDbModelTableTableManager get deckQuestionsDbModel =>
      $$DeckQuestionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.deckQuestionsDbModel,
      );
}
