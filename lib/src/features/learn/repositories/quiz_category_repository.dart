// lib/src/features/learn/repositories/quiz_category_repository.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_category_dao.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

class QuizCategoryRepository {
  QuizCategoryRepository(this._categoryDao);

  final QuizCategoryDao _categoryDao;

  Stream<List<QuizCategory>> watchAll() => _categoryDao.watchAll().map(
    (rows) => [for (final row in rows) row.toDomain()],
  );

  Future<QuizCategory?> getByName(String name) async {
    final row = await _categoryDao.getByName(name.trim());
    return row?.toDomain();
  }

  Future<QuizCategory> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty');
    }

    final id = generateId();
    await _categoryDao.insertCategory(
      QuizCategoriesDbModelCompanion.insert(id: Value(id), name: trimmed),
    );

    final created = await _categoryDao.getByName(trimmed);
    return created!.toDomain();
  }

  /// Returns an existing category matching [name] or creates one.
  Future<QuizCategory> getOrCreate(String name) async {
    final trimmed = name.trim();
    final existing = await _categoryDao.getByName(trimmed);
    if (existing != null) return existing.toDomain();

    try {
      return await create(trimmed);
    } on Exception {
      final concurrent = await _categoryDao.getByName(trimmed);
      if (concurrent != null) return concurrent.toDomain();
      rethrow;
    }
  }

  Future<void> rename(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty');
    }
    await _categoryDao.rename(id, trimmed);
  }

  Future<void> delete(String id) => _categoryDao.deleteCategory(id);
}
