// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_activity_dao.dart';

// ignore_for_file: type=lint
mixin _$QuizActivityDaoMixin on DatabaseAccessor<AppDatabase> {
  $DecksDbModelTable get decksDbModel => attachedDatabase.decksDbModel;
  $AttemptsDbModelTable get attemptsDbModel => attachedDatabase.attemptsDbModel;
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
  $AttemptAnswersDbModelTable get attemptAnswersDbModel =>
      attachedDatabase.attemptAnswersDbModel;
  QuizActivityDaoManager get managers => QuizActivityDaoManager(this);
}

class QuizActivityDaoManager {
  final _$QuizActivityDaoMixin _db;
  QuizActivityDaoManager(this._db);
  $$DecksDbModelTableTableManager get decksDbModel =>
      $$DecksDbModelTableTableManager(_db.attachedDatabase, _db.decksDbModel);
  $$AttemptsDbModelTableTableManager get attemptsDbModel =>
      $$AttemptsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.attemptsDbModel,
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
  $$QuestionOptionsDbModelTableTableManager get questionOptionsDbModel =>
      $$QuestionOptionsDbModelTableTableManager(
        _db.attachedDatabase,
        _db.questionOptionsDbModel,
      );
  $$AttemptAnswersDbModelTableTableManager get attemptAnswersDbModel =>
      $$AttemptAnswersDbModelTableTableManager(
        _db.attachedDatabase,
        _db.attemptAnswersDbModel,
      );
}
