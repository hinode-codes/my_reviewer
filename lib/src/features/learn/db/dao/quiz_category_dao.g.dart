// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_category_dao.dart';

// ignore_for_file: type=lint
mixin _$QuizCategoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $QuizCategoriesDbModelTable get quizCategoriesDbModel =>
      attachedDatabase.quizCategoriesDbModel;
  QuizCategoryDaoManager get managers => QuizCategoryDaoManager(this);
}

class QuizCategoryDaoManager {
  final _$QuizCategoryDaoMixin _db;
  QuizCategoryDaoManager(this._db);
  $$QuizCategoriesDbModelTableTableManager get quizCategoriesDbModel =>
      $$QuizCategoriesDbModelTableTableManager(
        _db.attachedDatabase,
        _db.quizCategoriesDbModel,
      );
}
