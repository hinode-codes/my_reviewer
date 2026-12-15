// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_dao.dart';

// ignore_for_file: type=lint
mixin _$QuestionDaoMixin on DatabaseAccessor<AppDatabase> {
  $QuizCategoriesDbModelTable get quizCategoriesDbModel =>
      attachedDatabase.quizCategoriesDbModel;
  $FoldersDbModelTable get foldersDbModel => attachedDatabase.foldersDbModel;
  $ScannedDocumentGroupsDbModelTable get scannedDocumentGroupsDbModel =>
      attachedDatabase.scannedDocumentGroupsDbModel;
  $ScannedDocumentsDbModelTable get scannedDocumentsDbModel =>
      attachedDatabase.scannedDocumentsDbModel;
  $QuestionsDbModelTable get questionsDbModel =>
      attachedDatabase.questionsDbModel;
  $QuestionOptionsDbModelTable get questionOptionsDbModel =>
      attachedDatabase.questionOptionsDbModel;
  $DecksDbModelTable get decksDbModel => attachedDatabase.decksDbModel;
  $DeckQuestionsDbModelTable get deckQuestionsDbModel =>
      attachedDatabase.deckQuestionsDbModel;
  QuestionDaoManager get managers => QuestionDaoManager(this);
}

class QuestionDaoManager {
  final _$QuestionDaoMixin _db;
  QuestionDaoManager(this._db);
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
  $$QuestionOptionsDbModelTableTableManager get questionOptionsDbModel =>
      $$QuestionOptionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.questionOptionsDbModel,
      );
  $$DecksDbModelTableTableManager get decksDbModel =>
      $$DecksDbModelTableTableManager(_db.attachedDatabase, _db.decksDbModel);
  $$DeckQuestionsDbModelTableTableManager get deckQuestionsDbModel =>
      $$DeckQuestionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.deckQuestionsDbModel,
      );
}
