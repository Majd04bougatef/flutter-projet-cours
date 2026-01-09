import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../Models/game.dart';

class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  factory SQLiteService() => _instance;
  SQLiteService._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "myapp.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE games (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        image TEXT,
        description TEXT,
        price INTEGER
      )
    ''');
  }

  Future<int> insertGame(Game game) async {
    final database = await db;
    final data = {
      'name': game.name,
      'image': game.image,
      'description': game.description,
      'price': game.price,
    };
    return await database.insert('games', data);
  }

  Future<List<Game>> getAllGames() async {
    final database = await db;
    final res = await database.query('games');
    return res.map((row) {
      return Game(
        row['image'] as String? ?? '',
        row['name'] as String? ?? '',
        (row['price'] as int?) ?? 0,
        row['description'] as String? ?? '',
      );
    }).toList();
  }

  Future<Game?> getGameById(int id) async {
    final database = await db;
    final res = await database.query('games', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) {
      final row = res.first;
      return Game(
        row['image'] as String? ?? '',
        row['name'] as String? ?? '',
        (row['price'] as int?) ?? 0,
        row['description'] as String? ?? '',
      );
    }
    return null;
  }

  Future<int> updateGame(int id, Game game) async {
    final database = await db;
    final data = {
      'name': game.name,
      'image': game.image,
      'description': game.description,
      'price': game.price,
    };
    return await database.update('games', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGame(int id) async {
    final database = await db;
    return await database.delete('games', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final database = await db;
    await database.close();
    _db = null;
  }
}
