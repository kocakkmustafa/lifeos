import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/write_failure.dart';

final pinnedTrackersProvider = Provider<List<Tracker>>((ref) {
  ref.watch(appRefreshProvider);
  final trackers = ref.watch(trackersProvider);
  final pinned = trackers
      .where((t) => !t.isArchived && t.pinnedRank != null)
      .toList();
  pinned.sort((a, b) => a.pinnedRank!.compareTo(b.pinnedRank!));
  return pinned;
});

class QuickAddRowState {
  final String value;
  final String note;
  final bool showNote;
  final bool boolValue;
  final String? error;

  /// When what stands in the row was begun; null while nothing does. It lives
  /// here and not in the screen, because the row outlives the screen.
  final DateTime? begunAt;

  const QuickAddRowState({
    required this.value,
    required this.note,
    required this.showNote,
    required this.boolValue,
    required this.error,
    this.begunAt,
  });

  bool get filled =>
      boolValue || value.trim().isNotEmpty || note.trim().isNotEmpty;

  /// The moment the row is stored under: a row begun on an earlier day keeps
  /// its day, every other one is of [now].
  DateTime entryTime(DateTime now) {
    final begun = begunAt;
    return begun != null && AppDay.dayOf(begun).isBefore(AppDay.dayOf(now))
        ? begun
        : now;
  }

  /// This row, begun at [now] unless it was begun before.
  QuickAddRowState begun(DateTime now) => QuickAddRowState(
    value: value,
    note: note,
    showNote: showNote,
    boolValue: boolValue,
    error: error,
    begunAt: filled ? begunAt ?? now : null,
  );

  QuickAddRowState copyWith({
    String? value,
    String? note,
    bool? showNote,
    bool? boolValue,
    String? error,
  }) {
    return QuickAddRowState(
      value: value ?? this.value,
      note: note ?? this.note,
      showNote: showNote ?? this.showNote,
      boolValue: boolValue ?? this.boolValue,
      error: error,
      begunAt: begunAt,
    );
  }
}

class QuickAddState {
  final Map<String, QuickAddRowState> rows;

  const QuickAddState({required this.rows});

  QuickAddState copyWith({Map<String, QuickAddRowState>? rows}) {
    return QuickAddState(rows: rows ?? this.rows);
  }
}

class QuickAddResult {
  final String? entryId;
  final String? error;

  /// Yazım (kapı dahil) hata attı; kayıt yapılmadı. UI genel hata gösterir.
  final bool writeFailed;

  const QuickAddResult({
    required this.entryId,
    required this.error,
    this.writeFailed = false,
  });
}

class QuickAddBatchResult {
  final List<String> entryIds;
  final bool hadInvalid;

  /// Bir yazım hata attı; döngü orada durdu (öncekiler [entryIds]'te).
  final bool writeFailed;

  const QuickAddBatchResult({
    required this.entryIds,
    required this.hadInvalid,
    this.writeFailed = false,
  });
}

final quickAddControllerProvider =
    NotifierProvider<QuickAddController, QuickAddState>(QuickAddController.new);

class QuickAddController extends Notifier<QuickAddState> {
  final Map<String, QuickAddRowState> _rows = {};

  @override
  QuickAddState build() {
    final pinned = ref.watch(pinnedTrackersProvider);
    final next = <String, QuickAddRowState>{};
    for (final tracker in pinned) {
      next[tracker.id] =
          _rows[tracker.id] ??
          const QuickAddRowState(
            value: '',
            note: '',
            showNote: false,
            boolValue: false,
            error: null,
          );
    }
    _rows
      ..clear()
      ..addAll(next);
    return QuickAddState(rows: Map<String, QuickAddRowState>.from(_rows));
  }

  void _put(String id, QuickAddRowState row) {
    _rows[id] = row.begun(ref.read(dayClockProvider)());
    state = state.copyWith(rows: Map<String, QuickAddRowState>.from(_rows));
  }

  void updateValue(String id, String value) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(value: value, error: null));
  }

  void updateNote(String id, String note) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(note: note));
  }

  void toggleNote(String id) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(showNote: !row.showNote));
  }

  void setBool(String id, bool value) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(boolValue: value, error: null));
  }

  void clearRow(String id) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(value: '', note: '', error: null, boolValue: false));
  }

  void setError(String id, String message) {
    final row = _rows[id];
    if (row == null) return;
    _put(id, row.copyWith(error: message));
  }

  Future<QuickAddResult> addOne({
    required Tracker tracker,
    required DateTime date,
  }) async {
    try {
      return await _addOne(tracker: tracker, date: date);
    } catch (e) {
      // Yalnız StateError/Exception/HiveError; diğer Error'lar (TypeError vb.)
      // yayılır.
      if (!isUserVisibleWriteFailure(e)) rethrow;
      // Ayrıntı/değer loglanmaz ve gösterilmez; yalnız tür adı.
      debugPrint('quick_add: write failed (${e.runtimeType})');
      return const QuickAddResult(
        entryId: null,
        error: null,
        writeFailed: true,
      );
    }
  }

  Future<QuickAddResult> _addOne({
    required Tracker tracker,
    required DateTime date,
  }) async {
    final row = _rows[tracker.id];
    if (row == null) {
      return const QuickAddResult(entryId: null, error: 'Missing row');
    }
    final note = row.note.trim().isEmpty ? null : row.note.trim();
    if (tracker.valueType == TrackerValueType.boolean) {
      if (!row.boolValue) {
        setError(tracker.id, 'Toggle to add');
        return const QuickAddResult(entryId: null, error: 'Invalid value');
      }
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: tracker.id,
        occurredAt: date,
        valueBool: true,
        note: note,
        meta: const {'source': 'quick_add'},
      );
      return QuickAddResult(entryId: id, error: null);
    }
    if (tracker.valueType == TrackerValueType.text) {
      final text = row.value.trim();
      if (text.isEmpty) {
        setError(tracker.id, 'Required');
        return const QuickAddResult(entryId: null, error: 'Invalid value');
      }
      final id = await TrackerEntryWriter.addEntryWithId(
        trackerId: tracker.id,
        occurredAt: date,
        valueText: text,
        note: note,
        meta: const {'source': 'quick_add'},
      );
      return QuickAddResult(entryId: id, error: null);
    }
    final parsed = _parseNumber(row.value);
    if (parsed == null ||
        (tracker.valueType == TrackerValueType.scale &&
            (parsed < (tracker.scaleMin ?? 0) ||
                parsed > (tracker.scaleMax ?? 10)))) {
      setError(tracker.id, 'Invalid number');
      return const QuickAddResult(entryId: null, error: 'Invalid number');
    }
    final id = await CategoryEntryWriter.addEntryWithId(
      categoryId: tracker.id,
      date: date,
      value: parsed,
      note: note,
      source: 'quick_add',
    );
    return QuickAddResult(entryId: id, error: null);
  }

  /// Stores every filled row: under [date] (now), or under the day before if
  /// the row was begun there.
  Future<QuickAddBatchResult> addAll({
    required List<Tracker> trackers,
    required DateTime date,
  }) async {
    final added = <String>[];
    var hadInvalid = false;
    for (final tracker in trackers) {
      final row = _rows[tracker.id];
      if (row == null) continue;
      final hasValue = tracker.valueType == TrackerValueType.boolean
          ? row.boolValue
          : row.value.trim().isNotEmpty;
      if (!hasValue && row.note.trim().isEmpty) continue;
      final result = await addOne(tracker: tracker, date: row.entryTime(date));
      if (result.writeFailed) {
        return QuickAddBatchResult(
          entryIds: added,
          hadInvalid: hadInvalid,
          writeFailed: true,
        );
      }
      if (result.entryId != null) {
        added.add(result.entryId!);
        clearRow(tracker.id);
      } else {
        hadInvalid = true;
      }
    }
    return QuickAddBatchResult(entryIds: added, hadInvalid: hadInvalid);
  }

  Future<void> undo(List<String> entryIds) async {
    for (final id in entryIds) {
      await TrackerEntryWriter.deleteEntry(id);
    }
  }

  double? _parseNumber(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    final value = double.tryParse(normalized);
    return value != null && value.isFinite ? value : null;
  }
}
