import 'package:flutter/foundation.dart';

import '../db/database_helper.dart';
import '../models/post_model.dart';

class PostProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  List<Post> _posts = [];
  List<Post> _filteredPosts = [];
  String _currentQuery = '';
  int? _selectedCategoryId;
  bool _showUncategorizedOnly = false;

  List<Post> get posts => _posts;
  List<Post> get filteredPosts => _filteredPosts;
  String get currentQuery => _currentQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  bool get showUncategorizedOnly => _showUncategorizedOnly;

  Future<void> fetchPosts() async {
    _posts = await _databaseHelper.getPosts();
    _applyFilter();
  }

  Future<void> addPost(Post post) async {
    await _databaseHelper.insertPost(post);
    await fetchPosts();
  }

  Future<void> updatePost(Post post) async {
    await _databaseHelper.updatePost(post);
    await fetchPosts();
  }

  Future<void> deletePost(int id) async {
    await _databaseHelper.deletePost(id);
    await fetchPosts();
  }

  Future<void> deleteMultiplePosts(List<int> ids) async {
    await _databaseHelper.deleteMultiplePosts(ids);
    await fetchPosts();
  }

  Future<Post?> getPostById(int id) async {
    return _databaseHelper.getPostById(id);
  }

  void searchPosts(String query) {
    _currentQuery = query.trim();
    _applyFilter();
  }

  void filterByCategory(int? categoryId) {
    _showUncategorizedOnly = false;
    _selectedCategoryId = categoryId;
    _applyFilter();
  }

  void filterUncategorized() {
    _showUncategorizedOnly = true;
    _selectedCategoryId = null;
    _applyFilter();
  }

  void clearCategoryFilter() {
    _showUncategorizedOnly = false;
    _selectedCategoryId = null;
    _applyFilter();
  }

  void _applyFilter() {
    Iterable<Post> result = _posts;

    if (_showUncategorizedOnly) {
      result = result.where((post) => post.categoryId == null);
    } else if (_selectedCategoryId != null) {
      result = result.where((post) => post.categoryId == _selectedCategoryId);
    }

    if (_currentQuery.isNotEmpty) {
      final lowerQuery = _currentQuery.toLowerCase();
      result = result.where((post) {
        return post.title.toLowerCase().contains(lowerQuery) ||
            post.content.toLowerCase().contains(lowerQuery);
      });
    }

    _filteredPosts = result.toList();
    notifyListeners();
  }
}
