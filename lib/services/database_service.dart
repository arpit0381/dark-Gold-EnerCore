import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class DatabaseService {
  // Singleton pattern
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      final path = AppConstants.dbName;
      return await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: AppConstants.dbVersion,
          onCreate: _createDB,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableAttendanceUsers} (
        ${AppConstants.colId} TEXT PRIMARY KEY,
        ${AppConstants.colName} TEXT NOT NULL,
        ${AppConstants.colDepartment} TEXT NOT NULL,
        ${AppConstants.colIsPresent} INTEGER NOT NULL DEFAULT 0,
        ${AppConstants.colMarkedTime} TEXT
      )
    ''');
    // Create index on id for fast lookup
    await db.execute(
      'CREATE INDEX idx_user_id ON ${AppConstants.tableAttendanceUsers}(${AppConstants.colId})',
    );
  }

  /// Insert a single user (replace on conflict)
  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert(
      AppConstants.tableAttendanceUsers,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Insert multiple users using batch for performance
  Future<void> insertMultipleUsers(List<UserModel> users) async {
    final db = await database;
    final batch = db.batch();
    for (final user in users) {
      batch.insert(
        AppConstants.tableAttendanceUsers,
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Get a user by ID, returns null if not found
  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableAttendanceUsers,
      where: '${AppConstants.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Mark a user as present. Returns false if already marked.
  Future<bool> markPresent(String id) async {
    final db = await database;
    final user = await getUserById(id);
    if (user == null) return false;
    if (user.isPresent) return false; // Already marked

    final now = DateTime.now();
    // Convert to 12-hour format
    final hour12 = now.hour > 12
        ? now.hour - 12
        : now.hour == 0
            ? 12
            : now.hour;
    final formattedTime =
        '${hour12.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} '
        '${now.hour >= 12 ? 'PM' : 'AM'}';

    await db.update(
      AppConstants.tableAttendanceUsers,
      {AppConstants.colIsPresent: 1, AppConstants.colMarkedTime: formattedTime},
      where: '${AppConstants.colId} = ?',
      whereArgs: [id],
    );
    return true;
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableAttendanceUsers,
      orderBy: AppConstants.colName,
    );
    return maps.map(UserModel.fromMap).toList();
  }

  /// Get only present users, most recently marked first
  Future<List<UserModel>> getPresentUsers() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableAttendanceUsers,
      where: '${AppConstants.colIsPresent} = ?',
      whereArgs: [1],
      orderBy: AppConstants.colMarkedTime,
    );
    return maps.map(UserModel.fromMap).toList();
  }

  /// Get only absent users
  Future<List<UserModel>> getAbsentUsers() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableAttendanceUsers,
      where: '${AppConstants.colIsPresent} = ?',
      whereArgs: [0],
      orderBy: AppConstants.colName,
    );
    return maps.map(UserModel.fromMap).toList();
  }

  /// Clear all records from the table
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete(AppConstants.tableAttendanceUsers);
  }

  /// Get attendance statistics
  Future<Map<String, int>> getStats() async {
    final db = await database;
    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableAttendanceUsers}',
    );
    final presentResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableAttendanceUsers} '
      'WHERE ${AppConstants.colIsPresent} = 1',
    );

    final total = Sqflite.firstIntValue(totalResult) ?? 0;
    final present = Sqflite.firstIntValue(presentResult) ?? 0;

    return {'total': total, 'present': present, 'absent': total - present};
  }

  /// Close the database (if needed)
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
