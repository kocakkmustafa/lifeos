import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Is the source of an encryption still needed? A target beside it proves
/// nothing: it may be empty or incomplete, and then the source is the only
/// copy. Only a comparison of the records decides.
abstract final class LeftoverSource {
  static const _provenKey = 'leftover_source_proven';

  /// One row of settings each, no records of a person.
  static const _settingsTables = {'app_settings', 'onboarding_states'};

  /// Every record of the source is in [database] with the same content. Reads
  /// only. The answer yes is kept for this very file: records changed or
  /// deleted later in the app do not turn it back. Without [database] only a
  /// kept answer counts. Anything that cannot be read is a no.
  static Future<bool> isCopied(
    Directory documents, {
    GeneratedDatabase Function()? database,
  }) async {
    try {
      final mark = await _mark(documents);
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_provenKey) == mark) return true;
      if (database == null) return false;
      if (!await _contained(_main(documents).path, database())) return false;
      await prefs.setString(_provenKey, mark);
      return true;
    } catch (_) {
      return false;
    }
  }

  static File _main(Directory documents) =>
      BackupLifecycle.openDatabaseSource(documents).last;

  static Future<String> _mark(Directory documents) async {
    final main = await _main(documents).stat();
    if (main.type != FileSystemEntityType.file || main.size == 0) {
      throw const FileSystemException('no main file');
    }
    final log = BackupLifecycle.openDatabaseSource(documents).first;
    final logSize = await log.exists() ? await log.length() : 0;
    return '${main.size}:${main.modified.millisecondsSinceEpoch}:$logSize';
  }

  /// Opened without a key on purpose: [plaintextFile] is the source from before
  /// the encryption, which never had one. Read only; the file itself goes with
  /// the person's consent.
  static Future<bool> _contained(
    String plaintextFile,
    GeneratedDatabase target,
  ) async {
    final source = raw.sqlite3.open(plaintextFile, mode: raw.OpenMode.readOnly);
    try {
      final tables = source.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\'",
      );
      if (tables.isEmpty) return false;
      for (final table in tables) {
        final name = table['name'] as String;
        if (_settingsTables.contains(name)) continue;
        // The whole row, not only its key: the same key may stand for other
        // content by now (a profile entered again, a counted number).
        final columns = [
          for (final c in source.select('PRAGMA table_info(${_quoted(name)})'))
            _quoted(c['name'] as String),
        ].join(', ');
        final query = 'SELECT $columns FROM ${_quoted(name)}';
        final wanted = {for (final row in source.select(query)) _row(row)};
        if (wanted.isEmpty) continue;
        for (final row in await target.customSelect(query).get()) {
          wanted.remove(_row(row.data));
        }
        if (wanted.isNotEmpty) return false;
      }
      return true;
    } finally {
      source.close();
    }
  }

  static String _row(Map<String, dynamic> row) =>
      jsonEncode(row.values.toList());

  static String _quoted(String name) => '"${name.replaceAll('"', '""')}"';
}
