import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import 'local_storage_interface.dart';

class SqliteRepository implements ILocalStorage {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await _dbHelper.database;
    return await db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await _dbHelper.database;
    return await db.query(table);
  }

  @override
  Future<Map<String, dynamic>?> queryById(String table, String idColumn, dynamic id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(table, where: '$idColumn = ?', whereArgs: [id], limit: 1);
    return maps.isNotEmpty ? maps.first : null;
  }

  @override
  Future<int> update(String table, Map<String, dynamic> data, String idColumn, dynamic id) async {
    final db = await _dbHelper.database;
    return await db.update(table, data, where: '$idColumn = ?', whereArgs: [id]);
  }

  @override
  Future<int> delete(String table, String idColumn, dynamic id) async {
    final db = await _dbHelper.database;
    return await db.delete(table, where: '$idColumn = ?', whereArgs: [id]);
  }
}
