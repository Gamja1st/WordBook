import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wordbook.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE searches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        word TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        summary TEXT
      )
    ''');
  }

  Future<int> insertSearch(String word) async {
    final db = await instance.database;
    return await db.insert('searches', {
      'word': word.toLowerCase().trim(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'summary': null,
    });
  }

  Future<int> getSearchCount(String word, DateTime? from) async {
    final db = await instance.database;
    final w = word.toLowerCase().trim();
    if (from == null) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM searches WHERE word = ?',
        [w],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } else {
      final result = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM searches WHERE word = ? AND timestamp >= ?',
        [w, from.millisecondsSinceEpoch],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    }
  }

  Future<String?> getSummary(String word) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT summary FROM searches WHERE word = ? AND summary IS NOT NULL ORDER BY timestamp DESC LIMIT 1',
      [word.toLowerCase().trim()],
    );
    if (result.isEmpty) return null;
    return result.first['summary'] as String?;
  }

  Future<void> updateSummary(String word, String summary) async {
    final db = await instance.database;
    final w = word.toLowerCase().trim();
    // Find the most recent search for this word and update its summary
    final rows = await db.rawQuery(
      'SELECT id FROM searches WHERE word = ? ORDER BY timestamp DESC LIMIT 1',
      [w],
    );
    if (rows.isNotEmpty) {
      final id = rows.first['id'] as int;
      await db.update('searches', {'summary': summary}, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<List<Map<String, dynamic>>> getRecentSearches({int limit = 20}) async {
    final db = await instance.database;
    return await db.rawQuery(
      'SELECT word, MAX(timestamp) as last_searched FROM searches GROUP BY word ORDER BY last_searched DESC LIMIT ?',
      [limit],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
