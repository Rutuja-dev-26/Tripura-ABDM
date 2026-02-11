import 'dart:io';
import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'db_schema/db_schema.dart';
import 'db_tables/db_tables.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _dbName = "MedixcelABDM.db";
  static const int _dbVersion = 3; // Increment this whenever you add tables or change schema

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  /// Get database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database
  Future<Database> _initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Called when DB is created for the first time
  Future<void> _onCreate(Database db, int version) async {
    await _createAllTables(db);
    print("⚡ Database created with version $version");
  }

  /// Called when DB version is incremented
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print("⚡ Upgrading DB from $oldVersion to $newVersion");

    // Always ensure new tables exist
    await _createAllTables(db);

    // Add future migrations here if needed
    // Example:
    // if (oldVersion < 4) {
    //   await db.execute("ALTER TABLE ${DbTables.userMaster} ADD COLUMN extraField TEXT;");
    // }
  }

  /// Create all tables safely
  Future<void> _createAllTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.userMaster} (
        ${DbSchema.userMaster}
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbTables.offlineAppLogData} (
        ${DbSchema.offlineAppLogData}
      )
    ''');

    print("⚡ All tables ensured");
  }

  /// Insert a row
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    // Ensure table exists before insert
    await db.execute('''
  CREATE TABLE IF NOT EXISTS ${DbTables.offlineAppLogData} (
    ${DbSchema.offlineAppLogData}
  )
''');
    return await db.insert(table, values);
  }

  /// Update rows
  Future<int> update(
      String table,
      Map<String, dynamic> values,
      String where,
      List<Object?> whereArgs,
      ) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }

  /// Delete rows
  Future<int> delete(String table, String where, List<Object?> whereArgs) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }

  /// Query all rows
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    return await db.query(table);
  }

  /// Query with custom WHERE
  Future<List<Map<String, dynamic>>> queryWhere(
      String table,
      String where,
      List<Object?> whereArgs,
      ) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs);
  }

  /// Get record by column
  Future<Map<String, dynamic>?> getRecordByColumn(
      String tableName, String column, dynamic value) async {
    final db = await database;
    final result = await db.query(
      tableName,
      where: "$column = ?",
      whereArgs: [value],
      limit: 1,
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  /// Print table info and data
  Future<void> printTableInfoAndData(String tableName) async {
    final db = await database;

    // Table structure
    final columns = await db.rawQuery("PRAGMA table_info($tableName)");
    print("📌 Structure of $tableName:");
    for (var col in columns) {
      print(
          "${col['cid']}: ${col['name']} (${col['type']}) NOT NULL=${col['notnull']} DEFAULT=${col['dflt_value']} PK=${col['pk']}");
    }

    // Table data
    final rows = await db.query(tableName);
    print("📌 Data in $tableName (Total rows: ${rows.length}):");
    for (var row in rows) {
      print("➡️ $row");
    }
  }

  /// Print row count
  Future<void> printRowCount(String tableName) async {
    final db = await database;
    final result = await db.rawQuery("SELECT COUNT(*) as count FROM $tableName");
    print("📊 $tableName has ${result.first['count']} rows");
  }

  /// Close DB
  Future close() async {
    final db = await database;
    await db.close();
    _database = null;
    print("Database closed");
  }
}
