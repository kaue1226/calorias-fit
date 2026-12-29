import 'dart:convert';

import 'package:flutter/services.dart';
import 'app_database.dart';
import 'package:sqflite/sqflite.dart';

class LocalRepository {
  LocalRepository._();
  static final instance = LocalRepository._();

  Future<void> seedFoodCatalog() async {
    final db = await AppDatabase.instance.database;
    await db.delete('food_catalog', where: 'source_label = ?', whereArgs: ['Open Food Facts']);
    final existingCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM food_catalog WHERE source_label = ?', ['Estimativa do caloriasFit'])) ?? 0;
    if (existingCount > 0) return;
    final text = await rootBundle.loadString('assets/data/foods.json');
    final foods = jsonDecode(text) as List<dynamic>;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      for (final item in foods) {
        final food = item as Map<String, dynamic>;
        final exists = await txn.query('food_catalog', columns: ['id'], where: 'name = ? AND brand IS NULL', whereArgs: [food['name']], limit: 1);
        if (exists.isEmpty) {
          await txn.insert('food_catalog', {'name': food['name'], 'base_unit': 'g', 'kcal_per_100': food['kcal'], 'source_label': 'Estimativa do caloriasFit', 'is_custom': 0, 'created_at': now, 'updated_at': now});
        }
      }
    });
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<List<Map<String, Object?>>> exercises(DateTime day) async {
    final db = await AppDatabase.instance.database;
    return db.query('exercise_entries', where: 'local_date = ?', whereArgs: [_date(day)], orderBy: 'time_of_day DESC');
  }

  Future<List<Map<String, Object?>>> meals(DateTime day) async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery('''SELECT meals.*, COALESCE(SUM(food_items.calculated_kcal), 0) AS total_kcal
      FROM meals LEFT JOIN food_items ON food_items.meal_id = meals.id
      WHERE meals.local_date = ? GROUP BY meals.id ORDER BY meals.time_of_day DESC''', [_date(day)]);
  }

  Future<List<Map<String, Object?>>> mealItems(int mealId) async => (await AppDatabase.instance.database).query('food_items', where: 'meal_id = ?', whereArgs: [mealId], orderBy: 'id');

  Future<Map<String, double>> totals(DateTime day) async {
    final db = await AppDatabase.instance.database;
    final date = _date(day);
    final exercise = Sqflite.firstIntValue(await db.rawQuery('SELECT CAST(COALESCE(SUM(final_kcal),0) AS INTEGER) FROM exercise_entries WHERE local_date = ?', [date])) ?? 0;
    final food = Sqflite.firstIntValue(await db.rawQuery('SELECT CAST(COALESCE(SUM(food_items.calculated_kcal),0) AS INTEGER) FROM meals LEFT JOIN food_items ON food_items.meal_id = meals.id WHERE meals.local_date = ?', [date])) ?? 0;
    return {'exercise': exercise.toDouble(), 'food': food.toDouble()};
  }

  DateTime _monday(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - 1));

  Future<Map<String, Object?>> bodyProfile() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('body_profile', where: 'id = 1', limit: 1);
    return rows.isEmpty ? {} : rows.first;
  }

  Future<void> saveBodyProfile({int? age, String? gender, double? weightKg, double? bodyFatPercent}) async {
    final db = await AppDatabase.instance.database;
    await db.insert('body_profile', {'id': 1, 'age_years': age, 'gender': gender, 'weight_kg': weightKg, 'body_fat_percent': bodyFatPercent, 'updated_at': DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> weeklyTarget([DateTime? date]) async {
    final db = await AppDatabase.instance.database;
    final monday = _monday(date ?? DateTime.now()).toIso8601String().substring(0, 10);
    final rows = await db.query('routine_versions', columns: ['weekly_training_target'], where: 'effective_from <= ?', whereArgs: [monday], orderBy: 'effective_from DESC', limit: 1);
    return rows.isEmpty ? 3 : (rows.first['weekly_training_target'] as num).toInt();
  }

  Future<void> setWeeklyTarget(int target) async {
    if (target < 1 || target > 7) throw ArgumentError.value(target, 'target', 'must be between 1 and 7');
    final db = await AppDatabase.instance.database;
    final now = DateTime.now();
    final start = _monday(now).add(const Duration(days: 7));
    final date = _date(start);
    await db.delete('routine_versions', where: 'effective_from = ?', whereArgs: [date]);
    await db.insert('routine_versions', {'effective_from': date, 'planned_weekdays': '[]', 'weekly_training_target': target, 'created_at': now.toIso8601String()});
  }

  Future<String?> setting(String key) async {
    final rows = await (await AppDatabase.instance.database).query('settings', columns: ['value'], where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async => (await AppDatabase.instance.database).insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Map<String, Object?>>> searchFoods(String query) async {
    final db = await AppDatabase.instance.database;
    return db.query('food_catalog', where: 'name LIKE ? OR brand LIKE ?', whereArgs: ['%$query%', '%$query%'], orderBy: 'name', limit: 30);
  }


  Future<Map<String, int>> streakStatus([DateTime? date]) async {
    final db = await AppDatabase.instance.database;
    final now = date ?? DateTime.now();
    final currentMonday = _monday(now);
    final target = await weeklyTarget(now);
    final dates = await db.rawQuery('SELECT DISTINCT local_date FROM exercise_entries WHERE local_date >= ? AND local_date <= ?', [_date(currentMonday), _date(currentMonday.add(const Duration(days: 6)))]);
    final thisWeekDays = dates.length;
    var streak = thisWeekDays >= target ? 1 : 0;
    var week = currentMonday.subtract(const Duration(days: 7));
    while (true) {
      final weekTarget = await weeklyTarget(week);
      final rows = await db.rawQuery('SELECT COUNT(DISTINCT local_date) AS days FROM exercise_entries WHERE local_date >= ? AND local_date <= ?', [_date(week), _date(week.add(const Duration(days: 6)))]);
      if ((rows.first['days'] as num).toInt() < weekTarget) break;
      streak++;
      week = week.subtract(const Duration(days: 7));
    }
    return {'target': target, 'activeDays': thisWeekDays, 'streakWeeks': streak};
  }

  Future<void> addExercise({required DateTime day, required String time, required String category, required String type, required double minutes, double? distance, double? stepsPerKm, required double estimate, required double finalKcal, required String source}) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    await db.insert('exercise_entries', {
      'local_date': _date(day), 'time_of_day': time, 'category': category,
      'activity_type': type, 'duration_minutes': minutes, 'distance_km': distance,
      'steps_per_km': stepsPerKm, 'estimated_kcal': estimate, 'final_kcal': finalKcal,
      'calorie_source': source, 'created_at': now, 'updated_at': now,
    });
  }

  Future<void> deleteExercise(int id) async => (await AppDatabase.instance.database).delete('exercise_entries', where: 'id = ?', whereArgs: [id]);

  Future<void> updateExercise(int id, Map<String, Object?> values) async => (await AppDatabase.instance.database).update('exercise_entries', {...values, 'updated_at': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [id]);

  Future<void> addMeal({required DateTime day, required String time, required String type, required List<FoodDraft> foods}) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      final mealId = await txn.insert('meals', {'local_date': _date(day), 'time_of_day': time, 'meal_type': type, 'created_at': now, 'updated_at': now});
      for (final food in foods) {
        await txn.insert('food_items', {'meal_id': mealId, 'name_snapshot': food.name, 'quantity': food.quantity, 'unit': food.unit, 'kcal_per_100_snapshot': food.kcalPer100, 'calculated_kcal': food.kcal, 'calorie_source': 'manual', 'created_at': now, 'updated_at': now});
      }
    });
  }

  Future<void> deleteMeal(int id) async => (await AppDatabase.instance.database).delete('meals', where: 'id = ?', whereArgs: [id]);

  Future<void> updateMeal(int id, {required String mealType, required List<FoodDraft> foods}) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.update('meals', {'meal_type': mealType, 'updated_at': now}, where: 'id = ?', whereArgs: [id]);
      await txn.delete('food_items', where: 'meal_id = ?', whereArgs: [id]);
      for (final food in foods) {
        await txn.insert('food_items', {'meal_id': id, 'name_snapshot': food.name, 'quantity': food.quantity, 'unit': food.unit, 'kcal_per_100_snapshot': food.kcalPer100, 'calculated_kcal': food.kcal, 'calorie_source': food.source, 'created_at': now, 'updated_at': now});
      }
    });
  }
}

class FoodDraft {
  const FoodDraft(this.name, this.quantity, this.unit, this.kcalPer100, this.kcal, {this.source = 'manual'});
  final String name;
  final double quantity;
  final String unit;
  final double kcalPer100;
  final double kcal;
  final String source;
}
