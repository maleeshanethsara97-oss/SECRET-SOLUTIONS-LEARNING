import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart' as mobile;

class Store {
  static late Database db;
  static Future<void> open() async {
    var f = mobile.databaseFactory;
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      f = databaseFactoryFfi;
    }
    db = await f.openDatabase(join(await f.getDatabasesPath(), 'ssl.db'),
        options: OpenDatabaseOptions(version: 1, onCreate: (d, _) async {
          await d.execute('CREATE TABLE done(lesson TEXT PRIMARY KEY)');
          await d.execute('CREATE TABLE attempts(course TEXT, score INTEGER, at TEXT)');
        }));
  }

  static Future<Set<String>> done() async =>
      (await db.query('done')).map((r) => r['lesson'] as String).toSet();
  static Future<void> complete(String id) => db.insert('done', {'lesson': id},
      conflictAlgorithm: ConflictAlgorithm.ignore);
  static Future<void> attempt(String course, int score) => db.insert('attempts',
      {'course': course, 'score': score, 'at': DateTime.now().toIso8601String()});
}
