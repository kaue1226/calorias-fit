import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const _databaseName = 'calorias_fit.db';
  static const _databaseVersion = 2;

  Database? _database;

  Future<Database> get database async {
    if (_database case final existing?) return existing;
    final basePath = await getDatabasesPath();
    final db = await openDatabase(
      p.join(basePath, _databaseName),
      version: _databaseVersion,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    _database = db;
    return db;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercise_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local_date TEXT NOT NULL,
        time_of_day TEXT NOT NULL,
        category TEXT NOT NULL CHECK (category IN ('cardio', 'training')),
        activity_type TEXT NOT NULL,
        duration_minutes REAL NOT NULL CHECK (duration_minutes > 0),
        distance_km REAL,
        steps_per_km REAL,
        estimated_kcal REAL NOT NULL DEFAULT 0,
        final_kcal REAL NOT NULL DEFAULT 0,
        calorie_source TEXT NOT NULL DEFAULT 'estimate'
          CHECK (calorie_source IN ('estimate', 'manual', 'watch')),
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_exercise_entries_date ON exercise_entries(local_date)',
    );

    await db.execute('''
      CREATE TABLE meals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local_date TEXT NOT NULL,
        time_of_day TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_meals_date ON meals(local_date)');

    await db.execute('''
      CREATE TABLE food_catalog (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        external_id TEXT,
        barcode TEXT,
        name TEXT NOT NULL,
        brand TEXT,
        base_unit TEXT NOT NULL DEFAULT 'g',
        kcal_per_100 REAL,
        serving_size REAL,
        serving_unit TEXT,
        source_label TEXT NOT NULL DEFAULT 'manual',
        is_custom INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_food_catalog_name ON food_catalog(name)');
    await db.execute('CREATE INDEX idx_food_catalog_barcode ON food_catalog(barcode)');

    await db.execute('''
      CREATE TABLE food_measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        food_id INTEGER NOT NULL REFERENCES food_catalog(id) ON DELETE CASCADE,
        unit_name TEXT NOT NULL,
        grams_or_ml REAL NOT NULL CHECK (grams_or_ml > 0),
        UNIQUE(food_id, unit_name)
      )
    ''');

    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meal_id INTEGER NOT NULL REFERENCES meals(id) ON DELETE CASCADE,
        food_id INTEGER REFERENCES food_catalog(id) ON DELETE SET NULL,
        name_snapshot TEXT NOT NULL,
        quantity REAL NOT NULL CHECK (quantity > 0),
        unit TEXT NOT NULL,
        kcal_per_100_snapshot REAL,
        calculated_kcal REAL NOT NULL DEFAULT 0,
        calorie_source TEXT NOT NULL DEFAULT 'catalog',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_food_items_meal ON food_items(meal_id)');

    await db.execute('''
      CREATE TABLE routine_versions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        effective_from TEXT NOT NULL,
        planned_weekdays TEXT NOT NULL,
        weekly_training_target INTEGER NOT NULL DEFAULT 3 CHECK (weekly_training_target BETWEEN 1 AND 7),
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE routine_exceptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        local_date TEXT NOT NULL UNIQUE,
        type TEXT NOT NULL CHECK (type IN ('rest', 'unavailable')),
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE body_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        age_years INTEGER,
        gender TEXT,
        weight_kg REAL,
        body_fat_percent REAL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("ALTER TABLE routine_versions ADD COLUMN weekly_training_target INTEGER NOT NULL DEFAULT 3 CHECK (weekly_training_target BETWEEN 1 AND 7)");
      await db.execute('''CREATE TABLE body_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        age_years INTEGER,
        gender TEXT,
        weight_kg REAL,
        body_fat_percent REAL,
        updated_at TEXT NOT NULL
      )''');
    }
  }
}
