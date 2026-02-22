import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lifeos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, age INTEGER,
        gender TEXT, height REAL, weight REAL, bmr REAL
      )
    ''');
    await db.execute('''
      CREATE TABLE health_configs (
        id INTEGER PRIMARY KEY AUTOINCREMENT, dailyCalories INTEGER,
        macroTargets TEXT, waterTargetLiters REAL, sleepTargetHours REAL, workoutSplit TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE education (
        id INTEGER PRIMARY KEY AUTOINCREMENT, interests TEXT,
        activeCourses TEXT, schoolOrExamInfo TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE finances (
        id INTEGER PRIMARY KEY AUTOINCREMENT, dailyIncome REAL,
        dailyExpense REAL, totalPortfolio REAL, riskProfile TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE life_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT, goals1Year TEXT,
        goals3Year TEXT, goals5Year TEXT, goals10Year TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE daily_logs (
        date TEXT PRIMARY KEY, waterIntake REAL, caloriesConsumed INTEGER,
        tasksCompleted INTEGER, sleepDuration REAL, stressIndex REAL
      )
    ''');
  }
}
