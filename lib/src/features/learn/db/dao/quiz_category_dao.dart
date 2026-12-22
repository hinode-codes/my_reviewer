// db/dao/quiz_category_dao.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'quiz_category_dao.g.dart';

@DriftAccessor(tables: [QuizCategoriesDbModel])
class QuizCategoryDao extends DatabaseAccessor<AppDatabase>
    with _$QuizCategoryDaoMixin {
  QuizCategoryDao(super.db);

  Stream<List<QuizCategoriesDbModelData>> watchAll() => (select(
    quizCategoriesDbModel,
  )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Future<QuizCategoriesDbModelData?> getById(String id) => (select(
    quizCategoriesDbModel,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<QuizCategoriesDbModelData?> getByName(String name) => (select(
    quizCategoriesDbModel,
  )..where((t) => t.name.equals(name))).getSingleOrNull();

  Future<List<QuizCategoriesDbModelData>> findByNameCaseInsensitive(
    String name,
  ) => (select(
    quizCategoriesDbModel,
  )..where((t) => t.name.lower().equals(name.toLowerCase()))).get();

  Future<void> insertCategory(QuizCategoriesDbModelCompanion entry) =>
      into(quizCategoriesDbModel).insert(entry);

  Future<int> rename(String id, String name) =>
      (update(quizCategoriesDbModel)..where((t) => t.id.equals(id))).write(
        QuizCategoriesDbModelCompanion(
          name: Value(name),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> deleteCategory(String id) =>
      (delete(quizCategoriesDbModel)..where((t) => t.id.equals(id))).go();
}
