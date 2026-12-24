import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Migration state machine states.
enum MigrationState {
  idle,
  precheck,
  copying,
  verifying,
  swapping,
  cleanup,
  done,
  failed,
}

/// A single journal entry recording a state transition or table checkpoint.
class JournalEntry {
  final MigrationState state;
  final String? tableName;
  final String? error;
  final DateTime timestamp;

  JournalEntry({
    required this.state,
    this.tableName,
    this.error,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'state': state.name,
        if (tableName != null) 'table': tableName,
        if (error != null) 'error': error,
        'ts': timestamp.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      state: MigrationState.values.firstWhere(
        (s) => s.name == json['state'],
        orElse: () => MigrationState.failed,
      ),
      tableName: json['table'] as String?,
      error: json['error'] as String?,
      timestamp: DateTime.tryParse(json['ts'] ?? '') ?? DateTime.now(),
    );
  }
}

/// Crash-safe migration journal.
///
/// Uses append-only JSON-lines format in the app's temp directory.
/// Each line is one [JournalEntry]. On crash, partial lines are detected
/// and the journal is treated as incomplete from the last valid entry.
class MigrationJournal {
  static const _journalFileName = 'lifeos_migration_journal.jsonl';

  File? _file;
  final List<JournalEntry> _entries = [];

  /// Tables successfully copied (populated from journal entries).
  final Set<String> _copiedTables = {};

  /// Current state derived from the last journal entry.
  MigrationState get currentState =>
      _entries.isNotEmpty ? _entries.last.state : MigrationState.idle;

  /// Set of tables that have been successfully copied.
  Set<String> get copiedTables => Set.unmodifiable(_copiedTables);

  /// All journal entries (read-only).
  List<JournalEntry> get entries => List.unmodifiable(_entries);

  /// Whether a journal file exists on disk.
  static Future<bool> exists() async {
    final file = await _journalFile();
    return file.existsSync();
  }

  /// Load existing journal from disk, or create a fresh one.
  /// Returns the loaded journal instance.
  static Future<MigrationJournal> load() async {
    final journal = MigrationJournal();
    journal._file = await _journalFile();

    if (journal._file!.existsSync()) {
      try {
        final lines = await journal._file!.readAsLines();
        for (final line in lines) {
          if (line.trim().isEmpty) continue;
          try {
            final json = jsonDecode(line) as Map<String, dynamic>;
            final entry = JournalEntry.fromJson(json);
            journal._entries.add(entry);

            // Track copied tables
            if (entry.state == MigrationState.copying &&
                entry.tableName != null &&
                entry.error == null) {
              journal._copiedTables.add(entry.tableName!);
            }
          } catch (e) {
            // Partial/corrupt line — stop reading here
            if (kDebugMode) {
              debugPrint('[Migration Journal] Skipping corrupt line: $e');
            }
            break;
          }
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[Migration Journal] Error reading journal: $e');
        }
      }
    }

    return journal;
  }

  /// Write a state transition to the journal.
  Future<void> writeState(MigrationState state) async {
    final entry = JournalEntry(state: state);
    _entries.add(entry);
    await _append(entry);
    if (kDebugMode) {
      debugPrint('[Migration] State: ${state.name}');
    }
  }

  /// Mark a specific table as successfully copied.
  Future<void> markTableCopied(String tableName) async {
    final entry = JournalEntry(
      state: MigrationState.copying,
      tableName: tableName,
    );
    _entries.add(entry);
    _copiedTables.add(tableName);
    await _append(entry);
    if (kDebugMode) {
      debugPrint('[Migration] Table copied: $tableName');
    }
  }

  /// Record an error in the journal.
  Future<void> writeError(MigrationState state, String error) async {
    final entry = JournalEntry(
      state: state,
      error: error,
    );
    _entries.add(entry);
    await _append(entry);
    if (kDebugMode) {
      debugPrint('[Migration] Error at ${state.name}: $error');
    }
  }

  /// Delete the journal file (called after successful migration).
  Future<void> delete() async {
    if (_file != null && _file!.existsSync()) {
      await _file!.delete();
    }
    _entries.clear();
    _copiedTables.clear();
  }

  /// Whether a specific table has been copied already.
  bool isTableCopied(String tableName) => _copiedTables.contains(tableName);

  // ── Private ──

  Future<void> _append(JournalEntry entry) async {
    _file ??= await _journalFile();
    final line = '${jsonEncode(entry.toJson())}\n';
    await _file!.writeAsString(line, mode: FileMode.append, flush: true);
  }

  static Future<File> _journalFile() async {
    final dir = await getTemporaryDirectory();
    return File(p.join(dir.path, _journalFileName));
  }
}
