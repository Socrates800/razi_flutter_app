import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category_model.dart';
import '../models/post_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _databaseName = 'blog_app.db';
  static const int _databaseVersion = 3;
  static const String tablePosts = 'posts';
  static const String tableCategories = 'categories';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCategories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color INTEGER NOT NULL,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tablePosts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        imagePath TEXT,
        categoryId INTEGER,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES $tableCategories(id) ON DELETE SET NULL
      )
    ''');

    await _seedDefaultCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableCategories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          color INTEGER NOT NULL,
          sortOrder INTEGER NOT NULL DEFAULT 0,
          createdAt TEXT NOT NULL
        )
      ''');

      final columns = await db.rawQuery('PRAGMA table_info($tablePosts)');
      final hasCategoryId = columns.any(
        (column) => column['name'] == 'categoryId',
      );
      if (!hasCategoryId) {
        await db.execute(
          'ALTER TABLE $tablePosts ADD COLUMN categoryId INTEGER REFERENCES $tableCategories(id) ON DELETE SET NULL',
        );
      }
      await _seedDefaultCategories(db);
    }

    if (oldVersion < 3) {
      final categoryColumns = await db.rawQuery(
        'PRAGMA table_info($tableCategories)',
      );
      final hasSortOrder = categoryColumns.any(
        (column) => column['name'] == 'sortOrder',
      );
      if (!hasSortOrder) {
        await db.execute(
          'ALTER TABLE $tableCategories ADD COLUMN sortOrder INTEGER NOT NULL DEFAULT 0',
        );
      }

      final categories = await db.query(
        tableCategories,
        columns: ['id'],
        orderBy: 'createdAt ASC, id ASC',
      );
      final batch = db.batch();
      for (var i = 0; i < categories.length; i++) {
        batch.update(
          tableCategories,
          {'sortOrder': i},
          where: 'id = ?',
          whereArgs: [categories[i]['id']],
        );
      }
      await batch.commit(noResult: true);
    }
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final now = DateTime.now().toIso8601String();
    final defaults = <Category>[
      Category(
        name: 'Technology',
        color: 0xFF4F46E5,
        sortOrder: 0,
        createdAt: DateTime.now(),
      ),
      Category(
        name: 'Business',
        color: 0xFFF97316,
        sortOrder: 1,
        createdAt: DateTime.now(),
      ),
      Category(
        name: 'Lifestyle',
        color: 0xFF10B981,
        sortOrder: 2,
        createdAt: DateTime.now(),
      ),
    ];
    for (final category in defaults) {
      await db.insert(tableCategories, {
        'name': category.name,
        'color': category.color,
        'sortOrder': category.sortOrder,
        'createdAt': now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<int> insertPost(Post post) async {
    final db = await database;
    return db.insert(tablePosts, post.toMap());
  }

  Future<List<Post>> getPosts() async {
    final db = await database;
    final maps = await db.query(tablePosts, orderBy: 'createdAt DESC');
    return maps.map(Post.fromMap).toList();
  }

  Future<List<Post>> filterPostsByCategory(int? categoryId) async {
    final db = await database;
    final maps = await db.query(
      tablePosts,
      where: categoryId == null ? null : 'categoryId = ?',
      whereArgs: categoryId == null ? null : [categoryId],
      orderBy: 'createdAt DESC',
    );
    return maps.map(Post.fromMap).toList();
  }

  Future<Post?> getPostById(int id) async {
    final db = await database;
    final maps = await db.query(
      tablePosts,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Post.fromMap(maps.first);
  }

  Future<int> updatePost(Post post) async {
    final db = await database;
    return db.update(
      tablePosts,
      post.toMap(),
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  Future<int> deletePost(int id) async {
    final db = await database;
    return db.delete(tablePosts, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteMultiplePosts(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(', ');
    return db.delete(
      tablePosts,
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
  }

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return db.insert(
      tableCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final maps = await db.query(
      tableCategories,
      orderBy: 'sortOrder ASC, createdAt ASC, name COLLATE NOCASE ASC',
    );
    return maps.map(Category.fromMap).toList();
  }

  Future<int> updateCategory(Category category) async {
    final db = await database;
    return db.update(
      tableCategories,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return db.delete(tableCategories, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateCategoryOrder(List<Category> categories) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < categories.length; i++) {
      batch.update(
        tableCategories,
        {'sortOrder': i},
        where: 'id = ?',
        whereArgs: [categories[i].id],
      );
    }
    await batch.commit(noResult: true);
  }
}
