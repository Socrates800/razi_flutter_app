import 'package:flutter/widgets.dart';

import '../db/database_helper.dart';
import '../models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  List<Category> _categories = [];

  List<Category> get categories => _categories;

  Future<void> fetchCategories() async {
    _categories = await _databaseHelper.getAllCategories();
    notifyListeners();
  }

  Future<void> addCategory({required String name, required int color}) async {
    final nextSort = _categories.length;
    final category = Category(
      name: name.trim(),
      color: color,
      sortOrder: nextSort,
      createdAt: DateTime.now(),
    );
    await _databaseHelper.insertCategory(category);
    await fetchCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _databaseHelper.updateCategory(category);
    await fetchCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _databaseHelper.deleteCategory(id);
    await fetchCategories();
  }

  Future<void> reorderCategories(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final updated = List<Category>.from(_categories);
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    _categories = updated;
    notifyListeners();
    await _databaseHelper.updateCategoryOrder(_categories);
    await fetchCategories();
  }

  Category? findById(int? id) {
    if (id == null) return null;
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }
}
