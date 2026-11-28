// The Dart tests run on sqflite_common_ffi's RECENT SQLite; Android runs
// sqflite on the device's SYSTEM SQLite, older on older Android. A clause
// that parses here can be a syntax error there — `INSERT … RETURNING` broke
// playlist creation and the whole account sync on Android 13 (2026-11-27).
// This test greps the app code for syntax newer than old system SQLite.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('pas de syntaxe SQLite trop récente pour le SQLite système Android', () {
    final banned = <String, RegExp>{
      'RETURNING (3.35)': RegExp(r"\bRETURNING\b"),
      'DROP COLUMN (3.35)': RegExp(r"\bDROP\s+COLUMN\b", caseSensitive: false),
      'opérateur JSON -> / ->> (3.38)': RegExp(r"'[^'\n]*\w\s*->>?\s*'\$"),
    };
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final lines = const LineSplitter().convert(
          utf8.decode(f.readAsBytesSync(), allowMalformed: true));
      for (var i = 0; i < lines.length; i++) {
        final l = lines[i].trimLeft();
        if (l.startsWith('//')) continue;
        for (final e in banned.entries) {
          if (e.value.hasMatch(l)) hits.add('${f.path}:${i + 1} ${e.key}');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('INSERT puis relecture par rowid rend l\'id TEXTE généré', () async {
    // Même recette que LocalDb._insertReturningId, même DDL que `playlists`.
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('''CREATE TABLE playlists (
      id TEXT PRIMARY KEY DEFAULT (lower(hex(randomblob(16)))),
      name TEXT NOT NULL)''');
    final ids = <String>[];
    for (final n in ['a', 'b']) {
      final rowid =
          await db.rawInsert('INSERT INTO playlists (name) VALUES (?)', [n]);
      final rows = await db
          .rawQuery('SELECT id, name FROM playlists WHERE rowid = ?', [rowid]);
      expect(rows.single['name'], n);
      ids.add(rows.single['id'] as String);
    }
    expect(ids.toSet().length, 2);
    expect(ids.first, matches(RegExp(r'^[0-9a-f]{32}$')));
    await db.close();
  });
}
