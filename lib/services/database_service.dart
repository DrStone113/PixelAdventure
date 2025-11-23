import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;

  // Singleton pattern
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'pixel_adventure.db');
    
    // DEVELOPMENT ONLY: Uncomment để xóa database cũ và tạo mới
    // await deleteDatabase(path);
    
    return await openDatabase(
      path,
      version: 2, // Tăng version để trigger migration
      onCreate: (db, version) async {
        // Tạo bảng scores local với user_id
        await db.execute('''
          CREATE TABLE local_scores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            user_name TEXT NOT NULL,
            score INTEGER NOT NULL,
            level_name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        // Tạo bảng game settings
        await db.execute('''
          CREATE TABLE game_settings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            key TEXT UNIQUE NOT NULL,
            value TEXT NOT NULL
          )
        ''');

        // Tạo bảng achievements
        await db.execute('''
          CREATE TABLE achievements (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            unlocked INTEGER DEFAULT 0,
            unlocked_at TEXT
          )
        ''');

        // Insert default achievements
        await db.insert('achievements', {
          'name': 'First Steps',
          'description': 'Complete your first level',
          'unlocked': 0
        });
        await db.insert('achievements', {
          'name': 'Fruit Collector',
          'description': 'Collect 50 fruits',
          'unlocked': 0
        });
        await db.insert('achievements', {
          'name': 'Speed Runner',
          'description': 'Complete a level in under 30 seconds',
          'unlocked': 0
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Migration: Kiểm tra và thêm cột user_id nếu chưa có
          try {
            await db.execute('ALTER TABLE local_scores ADD COLUMN user_id TEXT');
            // Set user_id mặc định cho records cũ
            await db.execute("UPDATE local_scores SET user_id = 'legacy-user' WHERE user_id IS NULL");
          } catch (e) {
            // Cột đã tồn tại, bỏ qua
            // ignore: avoid_print
            print('Column user_id already exists: $e');
          }
        }
      },
    );
  }

  // Lưu điểm local
  static Future<int> saveLocalScore({
    required String userId,
    required String userName,
    required int score,
    required String levelName,
  }) async {
    final db = await database;
    return await db.insert('local_scores', {
      'user_id': userId,
      'user_name': userName,
      'score': score,
      'level_name': levelName,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Lấy top scores local
  static Future<List<Map<String, dynamic>>> getLocalTopScores({int limit = 10}) async {
    final db = await database;
    return await db.query(
      'local_scores',
      orderBy: 'score DESC',
      limit: limit,
    );
  }

  // Lấy lịch sử của user theo user_id
  static Future<List<Map<String, dynamic>>> getUserHistory(String userId) async {
    final db = await database;
    return await db.query(
      'local_scores',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  // Lấy high score của level
  static Future<int> getHighScore(String levelName) async {
    final db = await database;
    final result = await db.query(
      'local_scores',
      columns: ['MAX(score) as max_score'],
      where: 'level_name = ?',
      whereArgs: [levelName],
    );
    if (result.isNotEmpty && result.first['max_score'] != null) {
      return result.first['max_score'] as int;
    }
    return 0;
  }

  // Lưu setting
  static Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'game_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Lấy setting
  static Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'game_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isNotEmpty) {
      return result.first['value'] as String;
    }
    return null;
  }

  // Lấy tất cả achievements
  static Future<List<Map<String, dynamic>>> getAchievements() async {
    final db = await database;
    return await db.query('achievements');
  }

  // Unlock achievement
  static Future<void> unlockAchievement(String name) async {
    final db = await database;
    await db.update(
      'achievements',
      {
        'unlocked': 1,
        'unlocked_at': DateTime.now().toIso8601String(),
      },
      where: 'name = ? AND unlocked = 0',
      whereArgs: [name],
    );
  }

  // Kiểm tra achievement đã unlock chưa
  static Future<bool> isAchievementUnlocked(String name) async {
    final db = await database;
    final result = await db.query(
      'achievements',
      where: 'name = ? AND unlocked = 1',
      whereArgs: [name],
    );
    return result.isNotEmpty;
  }
  
  // Lưu số sao của level
  static Future<void> saveLevelStars(String levelName, int stars) async {
    final db = await database;
    await db.insert(
      'game_settings',
      {
        'key': 'stars_$levelName',
        'value': stars.toString(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  // Lấy số sao của level
  static Future<int> getLevelStars(String levelName) async {
    final db = await database;
    final result = await db.query(
      'game_settings',
      where: 'key = ?',
      whereArgs: ['stars_$levelName'],
    );
    
    if (result.isNotEmpty) {
      return int.parse(result.first['value'] as String);
    }
    return 0;
  }
}
