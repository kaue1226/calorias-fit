import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

class BackupService {
  BackupService._();
  static final instance = BackupService._();
  static const _tables = ['exercise_entries', 'meals', 'food_catalog', 'food_measurements', 'food_items', 'routine_versions', 'routine_exceptions', 'body_profile', 'settings'];

  Future<bool> exportBackup() async {
    final db = await AppDatabase.instance.database;
    final data = <String, Object?>{'format': 'caloriasFit-backup', 'version': 1, 'createdAt': DateTime.now().toIso8601String(), 'tables': {for (final table in _tables) table: await db.query(table)}};
    final bytes = Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(data)));
    final result = await FilePicker.saveFile(dialogTitle: 'Salvar backup do caloriasFit', fileName: 'caloriasFit-backup-${DateTime.now().toIso8601String().substring(0, 10)}.json', mimeType: 'application/json', bytes: bytes);
    return result != null;
  }

  Future<bool> importBackup() async {
    final selected = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (selected.isEmpty) return false;
    final decoded = jsonDecode(utf8.decode(await selected.single.xFile.readAsBytes())) as Map<String, dynamic>;
    if (decoded['format'] != 'caloriasFit-backup' || decoded['version'] != 1 || decoded['tables'] is! Map<String, dynamic>) {
      throw const FormatException('Este arquivo não é um backup válido do caloriasFit.');
    }
    final tables = decoded['tables'] as Map<String, dynamic>;
    final db = await AppDatabase.instance.database;
    await db.transaction((txn) async {
      for (final table in _tables.reversed) { await txn.delete(table); }
      for (final table in _tables) {
        final rows = tables[table];
        if (rows is! List) continue;
        for (final row in rows) {
          if (row is Map) await txn.insert(table, Map<String, Object?>.from(row), conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
    });
    return true;
  }
}
