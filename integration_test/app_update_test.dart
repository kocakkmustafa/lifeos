// Screen test for the Android emulator (L2-018, L2-051): the app is updated
// over an installed 1.6.1 in which a guest and two accounts kept records. It
// is not run by `flutter test`: integration_test/android_update_trial.py
// builds 1.6.1 with app_update_old.dart and this tree with this file, installs
// one over the other and starts a phase at a time. All data is invented.
//
// 1.6.1 knew an owner only for part of what it kept. What named nobody was
// shown to everybody; the update gives it to the first account of the phone,
// here `a`, and never to another one. Everything else stays with its writer.
//
// Phases after the update, with the switches of the store build:
//   first, again       the account that was signed in, its first two starts
//   b, guest           the other two
// and then with the single store switched on over the same install:
//   enter-a, store-a, enter-b, store-b, enter-guest, store-guest
//                      the app hands over whoever is signed in at its start
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:awesome_notifications_schedules/awesome_notifications_schedules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/export/export_finance_scope.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/export/full_export_actions.dart';
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/app_update.dart';

/// Kinds of records a screen lists by the words of the person.
const _screens = {
  'budget': '/finance/budget',
  'saving goal': '/finance/goals',
  'payment': '/finance/subscriptions',
  'thing': '/assets',
  'routine': '/routines',
  'course': '/education/courses',
  'life goal': '/life/goals/new',
  'tracker': '/trackers',
};

/// Tables of a record form that 1.6.1 had but never wrote, with the reason.
const _neverWritten = {
  'goal_progress_logs': 'the goal screen of 1.6.1 kept no progress',
  'portfolio_snapshots': '1.6.1 kept the days of the portfolio in a box',
};

void main() => updateTrial((trial, phase) async {
  final check = _Check(trial);
  switch (phase) {
    case 'first':
      // The update itself signs nobody out.
      expect(ScopeService.currentUserId(), trial.scopes['a']);
      await check.nothingLost();
      await check.sees('a', phase);
      await check.keepDump();
    case 'again':
      expect(ScopeService.currentUserId(), trial.scopes['a']);
      await check.sameDump();
      await check.exports('a');
    case 'b' || 'guest':
      await trial.become(phase);
      await check.nothingLost();
      await check.sees(phase, phase);
    case 'enter-a' || 'enter-b' || 'enter-guest':
      await trial.become(phase.split('-').last);
    case 'store-a' || 'store-b' || 'store-guest':
      await check.singleStore(phase.split('-').last, phase);
    default:
      fail('unknown phase $phase');
  }
});

class _Check {
  _Check(this.trial);

  final UpdateTrial trial;

  WidgetTester get tester => trial.tester;
  AppDatabase get db => trial.db as AppDatabase;

  String scopeOf(String who) => trial.scopes[who]!;
  String refOf(String who) => FinanceOwnerRefs.forScope(scopeOf(who));

  /// Boxes the app has not opened yet are read the way the export reads them.
  Future<OldStore> dump() => trial.dump(
    closedBox: (name) async {
      if ((old.boxes[name] as Map?)?.isEmpty ?? true) return null;
      return FullExportService(
        databases: const {},
        appVersion: '',
        financeScope: () => const NoFinanceOwnerScope(),
      ).readBoxReadOnly(
        name,
        (box) async =>
            box == null ? null : {for (final k in box.keys) k: box.get(k)},
      );
    },
  );

  late final OldStore old = () {
    final read = jsonDecode(trial.file('trial_old_store').readAsStringSync());
    return (
      rows: (read['rows'] as Map).cast<String, Object?>(),
      boxes: (read['boxes'] as Map).cast<String, Object?>(),
    );
  }();

  // ── Who owns what after the update ──────────────────────────────────

  /// The owner of a row of 1.6.1; null: the table names none, then or now.
  String? _rowOwner(String table, Map<Object?, Object?> row) {
    final named = row[OwnedRows.column];
    if (named is String && named.isNotEmpty) return named;
    return OwnedRows.covers(table) ? refOf('a') : null;
  }

  /// The owner of a box entry of 1.6.1.
  String _entryOwner(String key, Object? value) {
    for (final who in ['a', 'b', 'guest']) {
      if (key.startsWith('${scopeOf(who)}::') ||
          key.startsWith('o:${refOf(who)}|') ||
          value is Map && '${value['_financeOwnerV1']}'.contains(refOf(who))) {
        return refOf(who);
      }
    }
    return refOf('a');
  }

  static Set<String> _words(Object? of) => {
    for (final m in RegExp(
      '$marker (guest|a|b) [a-z ]+',
    ).allMatches(jsonEncode(of)))
      m[0]!,
  };

  /// The words of every record of 1.6.1 that [who] has after the update.
  Set<String> wordsOf(String who) => {
    for (final t in old.rows.entries)
      for (final row in t.value! as List)
        if (_rowOwner(t.key, row as Map) == refOf(who)) ..._words(row),
    for (final b in old.boxes.entries)
      for (final e in (b.value! as Map).entries)
        if (_entryOwner('${e.key}', e.value) == refOf(who)) ..._words(e.value),
  };

  // ── Nothing is lost ─────────────────────────────────────────────────

  /// Every row and every box entry of 1.6.1 is still there, unchanged, under
  /// the owner it belongs to and under nobody else.
  Future<void> nothingLost() async {
    // The trial itself: 1.6.1 wrote every kind as every person.
    for (final who in ['a', 'b', 'guest']) {
      final written = _words([old.rows, old.boxes]);
      expect(
        written.where((w) => w.startsWith('$marker $who ')),
        hasLength(19),
        reason: 'records of $who in 1.6.1',
      );
    }
    // Every kind the app moves, by its own lists: one that comes later and
    // that nobody writes in 1.6.1 turns this red.
    final moved = {
      for (final form in kRecordForms) ?form.table,
      for (final family in SingleStoreFamily.values) ...family.tables,
    };
    expect(
      {
        for (final table in moved)
          if ((old.rows[table] as List? ?? const []).length < 3) table,
      },
      _neverWritten.keys.toSet(),
      reason: 'moved tables without a row of each person in 1.6.1',
    );
    final now = await dump();
    final faults = <String>[];
    for (final t in old.rows.entries) {
      final rows = [...(now.rows[t.key] as List? ?? const [])];
      for (final before in (t.value! as List).cast<Map<Object?, Object?>>()) {
        // A goal 1.6.1 saved without an id gets one at its handover.
        final unnamed = before['id'] == '';
        final columns = before.keys.where(
          (c) => c != OwnedRows.column && !(unnamed && c == 'id'),
        );
        final at = rows.indexWhere(
          (r) => columns.every((c) => plain(before[c]) == (r as Map)[c]),
        );
        if (at < 0) {
          faults.add('row lost or changed: ${t.key} ${before['id']}');
          continue;
        }
        final row = rows.removeAt(at) as Map;
        final owner = _rowOwner(t.key, before);
        if (unnamed &&
            (row['id'] == '') == await _handedOverOnce(owner ?? '', t.key)) {
          faults.add('row without an id: ${t.key} now "${row['id']}"');
        }
        if (row.containsKey(OwnedRows.column) &&
            row[OwnedRows.column] != owner) {
          faults.add('row of another owner: ${t.key} ${before['id']}');
        }
      }
    }
    for (final b in old.boxes.entries) {
      final held = now.boxes[b.key] as Map? ?? const {};
      for (final e in (b.value! as Map).entries) {
        final key = '${e.key}', value = jsonEncode(e.value);
        final keys = [
          for (final h in held.entries)
            if (jsonEncode(h.value) == value) '${h.key}',
        ];
        final named = key.contains('::') || key.startsWith('o:');
        if (keys.length != 1 ||
            (keys.single != key &&
                (named || keys.single != '${scopeOf('a')}::$key'))) {
          faults.add('entry lost, changed or moved: ${b.key} $key -> $keys');
        }
      }
    }
    expect(faults, isEmpty);
  }

  /// How many rows of [table] 1.6.1 wrote for [ref].
  int _rowsOf(String ref, String table) => [
    for (final r in old.rows[table]! as List)
      if (_rowOwner(table, r as Map) == ref) r,
  ].length;

  /// Whether [table] of [ref] was handed over, taken back since or not.
  Future<bool> _handedOverOnce(String ref, String table) async {
    final family = SingleStoreFamily.ofTable(table);
    return family != null &&
        (await legacyHandover(db).log(ref, family: family)).isNotEmpty;
  }

  Future<void> keepDump() async {
    final now = await dump();
    await trial
        .file('trial_first_dump')
        .writeAsString(jsonEncode([_personal(now.rows), now.boxes]));
  }

  /// The next start of the app changes no record.
  Future<void> sameDump() async {
    final now = await dump();
    expect(
      jsonEncode([_personal(now.rows), now.boxes]),
      await trial.file('trial_first_dump').readAsString(),
    );
  }

  static Map<String, Object?> _personal(Map<String, Object?> rows) => {
    for (final t in rows.entries)
      if (OwnedRows.covers(t.key)) t.key: t.value,
  };

  // ── What a person sees ──────────────────────────────────────────────

  Future<void> sees(String who, String name) async {
    await _passGates();
    await exports(who);
    await reminders(who);
    await programs(who);
    await screens(who, name);
  }

  /// The first-run gates; each account has its own.
  Future<void> _passGates() async {
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    router.go('/home');
    router.refresh();
    await trial.until('home screen', () => _there(find.byType(LifeDock)));
  }

  /// "Your data" of this person: all their records and nobody else's.
  Future<void> exports(String who) async {
    final made = trial.container.read(fullExportActionsProvider);
    final file = await made.create(readme: '');
    final archive = ZipDecoder().decodeBytes(await file.readAsBytes());
    final words = {
      for (final f in archive.files)
        if (f.isFile)
          ...RegExp(
            '$marker (guest|a|b) [a-z ]+',
          ).allMatches(utf8.decode(f.content)).map((m) => m[0]!),
    };
    await made.discard();
    expect(words, wordsOf(who), reason: 'the export of $who');
  }

  /// The routines, and with them their reminders, are those of `a`. A planned
  /// notice carries no name; the three times tell them apart.
  Future<void> reminders(String who) async {
    if (!Platform.isAndroid) return;
    final planned = await AwesomeNotificationsSchedules()
        .listScheduledNotifications();
    final times = {
      for (final n in planned)
        if (n.schedule?.toMap() case {
          'hour': final int hour,
          'minute': 15,
        } when hour < 4)
          hour,
    };
    expect(
      times,
      who == 'a' ? {1, 2, 3} : isEmpty,
      reason: 'planned reminders while $who is the user',
    );
  }

  Future<void> screens(String who, String name) async {
    final mine = wordsOf(who);
    for (final MapEntry(key: kind, value: path) in _screens.entries) {
      router.go('/home');
      await pumpFor(tester);
      router.go(path);
      await pumpFor(tester, const Duration(seconds: 2));
      final expected = {
        for (final w in ['a', 'b', 'guest'])
          if (mine.contains('$marker $w $kind')) '$marker $w $kind',
      };
      final seen = <String>{};
      // A long list builds its lower part only when it is scrolled.
      for (var i = 0; i < 12; i++) {
        seen.addAll(_shown(kind));
        if (i == 0) await trial.picture('$name-${kind.replaceAll(' ', '-')}');
        if (i > 1 && seen.containsAll(expected)) break;
        final list = find.byType(Scrollable).hitTestable();
        if (!_there(list)) continue;
        await tester.drag(
          list.first,
          const Offset(0, -250),
          warnIfMissed: false,
        );
        await pumpFor(tester);
      }
      expect(seen, expected, reason: '$path of $who');
    }
  }

  /// The running programs the program screens read.
  Future<void> programs(String who) async {
    final runs = await trial.container
        .read(programsRepositoryProvider)
        .activeEnrollments();
    expect(
      [for (final r in runs) r.programId]..sort(),
      [
        for (final row in old.rows['program_enrollments']! as List)
          if (_rowOwner('program_enrollments', row as Map) == refOf(who))
            '${row['program_id']}',
      ]..sort(),
      reason: 'the running programs of $who',
    );
  }

  Set<String> _shown(String kind) => {
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      for (final m in RegExp(
        '$marker (guest|a|b) $kind\\b',
      ).allMatches(text.text.toPlainText()))
        m[0]!,
  };

  bool _there(Finder finder) => finder.evaluate().isNotEmpty;

  // ── The single store ────────────────────────────────────────────────

  Future<bool> _handedOver(LegacyHandover handover, String ref) async {
    for (final family in SingleStoreFamily.values) {
      if (!await handover.isOn(ref, family: family)) return false;
    }
    return true;
  }

  /// The old store is retired for [who]: the copy and the handover run at the
  /// start, the screens show the same from the new store, no old row or entry
  /// is gone, and the way back shows the same once more.
  Future<void> singleStore(String who, String name) async {
    expect(kLegacyCopyEnabled && kLegacyHandoverEnabled, isTrue);
    expect(ScopeService.currentScope(), scopeOf(who));
    final ref = refOf(who);
    final handover = legacyHandover(db);
    // The app does it by itself, behind its first screen. The step before
    // this one closed the app in the middle of it: it is taken up again.
    final waited = Stopwatch()..start();
    while (waited.elapsed < const Duration(minutes: 7) &&
        !await _handedOver(handover, ref)) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    if (!await _handedOver(handover, ref)) {
      final why = await startLegacyHandoverRuntime(
        db,
        brain: () => trial.container.read(brainPersistenceOwnerProvider),
      );
      final runs = await db
          .customSelect(
            'SELECT run_id, count(*) AS n, count(finished_at) AS ended '
            'FROM legacy_copy_runs GROUP BY run_id',
          )
          .get();
      fail(
        '$who was not handed over: ${why?.reason}; '
        'copy runs: ${[for (final r in runs) r.data]}',
      );
    }
    final now = await dump();
    for (final family in SingleStoreFamily.values) {
      // As many records as old rows, for this person and this family.
      for (final table in family.tables) {
        // [nothingLost] compares these rows with those of 1.6.1.
        final rows = [
          for (final r in now.rows[table]! as List)
            if (_rowOwner(table, r as Map) == ref) r['id'],
        ];
        expect(rows, hasLength(_rowsOf(ref, table)), reason: table);
        final records = await db
            .customSelect(
              "SELECT source_ref FROM records WHERE owner_ref = '$ref' "
              "AND source_ref LIKE 'drift/$table/%'",
            )
            .get();
        expect(
          {for (final r in records) r.read<String>('source_ref')},
          {for (final id in rows) legacyDriftSourceRef(table, '$id')},
          reason: 'records of $table',
        );
      }
    }
    await nothingLost();
    await _passGates();
    await exports(who);
    await programs(who);
    await screens(who, name);

    for (final family in SingleStoreFamily.values) {
      final back = await handover.rollback(ref, 'trial', family: family);
      expect(back.step, LegacyHandoverStep.rolledBack, reason: back.reason);
    }
    await nothingLost();
    await exports(who);
  }
}
