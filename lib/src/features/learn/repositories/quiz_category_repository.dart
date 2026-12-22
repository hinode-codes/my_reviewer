// lib/src/features/learn/repositories/quiz_category_repository.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_category_dao.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

sealed class CategoryRenameResult {
  const CategoryRenameResult();
}

final class CategoryRenameSucceeded extends CategoryRenameResult {
  const CategoryRenameSucceeded();
}

final class CategoryRenameUnchanged extends CategoryRenameResult {
  const CategoryRenameUnchanged();
}

final class CategoryRenameConflict extends CategoryRenameResult {
  const CategoryRenameConflict(this.existing);

  final QuizCategory existing;
}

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

  /// Returns an existing category matching [name] (case-insensitively) or
  /// creates one.
  Future<QuizCategory> getOrCreate(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty');
    }

    final exact = await _categoryDao.getByName(trimmed);
    if (exact != null) return exact.toDomain();

    final matches = await _categoryDao.findByNameCaseInsensitive(trimmed);
    if (matches.isNotEmpty) return matches.first.toDomain();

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

  /// Renames [id] to [name] unless another category matches case-insensitively,
  /// in which case [CategoryRenameConflict] is returned so the caller can offer
  /// to merge.
  Future<CategoryRenameResult> renameSafely(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Category name cannot be empty');
    }

    final current = await _categoryDao.getById(id);
    if (current == null) {
      throw StateError('Category $id no longer exists.');
    }

    if (current.name == trimmed) {
      return const CategoryRenameUnchanged();
    }

    final matches = await _categoryDao.findByNameCaseInsensitive(trimmed);
    for (final match in matches) {
      if (match.id != id) {
        return CategoryRenameConflict(match.toDomain());
      }
    }

    try {
      await _categoryDao.rename(id, trimmed);
      return const CategoryRenameSucceeded();
    } on Exception {
      final concurrent = await _categoryDao.findByNameCaseInsensitive(trimmed);
      for (final match in concurrent) {
        if (match.id != id) {
          return CategoryRenameConflict(match.toDomain());
        }
      }
      rethrow;
    }
  }

  Future<void> delete(String id) => _categoryDao.deleteCategory(id);
}
