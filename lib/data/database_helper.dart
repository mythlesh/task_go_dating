import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _tableName = 'products';
  static const String _metadataTableName = 'metadata';
  static const String _timestampKey = 'last_updated';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'products_cache.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        imageUrl TEXT NOT NULL,
        category TEXT NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        inStock INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_metadataTableName (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> saveProducts(List<Product> products) async {
    final db = await database;
    final batch = db.batch();

    await db.delete(_tableName);

    for (final product in products) {
      batch.insert(_tableName, {
        'id': product.id,
        'name': product.name,
        'description': product.description,
        'price': product.price,
        'imageUrl': product.imageUrl,
        'category': product.category,
        'rating': product.rating,
        'reviewCount': product.reviewCount,
        'inStock': product.inStock ? 1 : 0,
      });
    }

    await batch.commit(noResult: true);
    await _updateTimestamp();
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);

    return List.generate(maps.length, (i) {
      return Product(
        id: maps[i]['id'],
        name: maps[i]['name'],
        description: maps[i]['description'],
        price: maps[i]['price'],
        imageUrl: maps[i]['imageUrl'],
        category: maps[i]['category'],
        rating: maps[i]['rating'],
        reviewCount: maps[i]['reviewCount'],
        inStock: maps[i]['inStock'] == 1,
      );
    });
  }

  Future<void> _updateTimestamp() async {
    final db = await database;
    await db.insert(_metadataTableName, {
      'key': _timestampKey,
      'value': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DateTime?> getLastUpdated() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      _metadataTableName,
      where: 'key = ?',
      whereArgs: [_timestampKey],
    );

    if (result.isNotEmpty) {
      return DateTime.parse(result.first['value']);
    }
    return null;
  }

  Future<bool> isCacheValid() async {
    final lastUpdated = await getLastUpdated();
    if (lastUpdated == null) return false;

    final now = DateTime.now();
    final difference = now.difference(lastUpdated);
    return difference.inMinutes < 5;
  }

  Future<void> clearCache() async {
    final db = await database;
    await db.delete(_tableName);
    await db.delete(
      _metadataTableName,
      where: 'key = ?',
      whereArgs: [_timestampKey],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
