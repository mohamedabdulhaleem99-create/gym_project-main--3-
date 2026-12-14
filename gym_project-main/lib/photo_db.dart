import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class ProgressPhoto {
  final int? id;
  final String path;
  final DateTime date;

  const ProgressPhoto({
    this.id,
    required this.path,
    required this.date,
  });

  Map<String, Object?> toMap() => {
        'path': path,
        'created_at': date.toIso8601String(),
      };

  factory ProgressPhoto.fromMap(Map<String, Object?> map) {
    return ProgressPhoto(
      id: map['id'] as int?,
      path: map['path'] as String,
      date: DateTime.parse(map['created_at'] as String),
    );
  }

  String get dateLabel => date.toString().substring(0, 16);
}

class PhotoDb {
  static Database? _db;

  static Future<Database> get database async {
    return _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'liftiq.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE progress_photos('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'path TEXT NOT NULL, '
          'created_at TEXT NOT NULL)',
        );
      },
      onOpen: (db) {
        return db.execute(
          'CREATE TABLE IF NOT EXISTS progress_photos('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'path TEXT NOT NULL, '
          'created_at TEXT NOT NULL)',
        );
      },
    );
  }

  static Future<void> insert(ProgressPhoto photo) async {
    final db = await database;
    await db.insert('progress_photos', photo.toMap());
  }

  static Future<List<ProgressPhoto>> all() async {
    final db = await database;
    final rows = await db.query(
      'progress_photos',
      orderBy: 'created_at DESC',
    );
    return rows.map(ProgressPhoto.fromMap).toList();
  }
}

// Placeholder only: this currently keeps the photo on the device.
// Connect Supabase Storage or Firebase Storage here later if required.
Future<String> uploadToCloud(File file) async {
  return file.path;
}
