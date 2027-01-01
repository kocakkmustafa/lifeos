// Shared by the two entry points of the update trial: the 1.6.1 app
// (app_update_old.dart) and the app of this tree (app_update_test.dart).
// integration_test/android_update_trial.py copies this file into the source
// of 1.6.1, so it uses only what both versions have.
//
// Files in the app's documents folder:
//   trial_phase    written by the script: what this start has to do
//   trial_people   written by the script: {"a": address, "b": address,
//                  "password": ...} of the local stack
//   trial_shot     written here: "take a picture now"; the script deletes it
//   trial_result   written here: "PASS" or "FAIL: ..."
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' show GeneratedDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/app.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/main.dart' as app;

/// Every invented record of the trial begins with this word, then the letter
/// of who wrote it.
const marker = 'Zzq';

/// Real frames for [time]; the app never comes to rest by itself.
Future<void> pumpFor(
  WidgetTester tester, [
  Duration time = const Duration(seconds: 1),
]) async {
  for (var i = 0; i < time.inMilliseconds ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs the phase the script asked for and writes its result.
void updateTrial(Future<void> Function(UpdateTrial trial, String phase) body) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('update trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final trial = UpdateTrial(tester, documents);
    final phase = (await trial.file('trial_phase').readAsString()).trim();
    final result = trial.file('trial_result');
    try {
      await trial._start();
      await body(trial, phase);
      // Let the last write reach the disk before the app is closed.
      await pumpFor(tester, const Duration(seconds: 2));
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('app_update'))
          .join('\n');
      final report = 'FAIL: $error\n$where';
      debugPrint(report);
      try {
        await trial.picture('failed-$phase');
      } catch (noPicture) {
        debugPrint('no picture of the failure: ${noPicture.runtimeType}');
      }
      await result.writeAsString(report, flush: true);
      rethrow;
    }
  });
}

class UpdateTrial {
  UpdateTrial(this.tester, this.documents);

  final WidgetTester tester;
  final Directory documents;

  File file(String name) => File('${documents.path}/$name');

  ProviderContainer get container => ProviderScope.containerOf(
    tester.element(find.byType(LifeOSApp)),
    listen: false,
  );

  GeneratedDatabase get db => container.read(appDatabaseProvider);

  AuthService get _auth => container.read(authServiceProvider);

  /// Starts the app as a person does and waits for its stores and the server.
  Future<void> _start() async {
    // main() installs its own error handlers. They stay until the start is
    // over, as for a person; then the test takes its own back.
    final onFlutterError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    await app.main();
    await until(
      'database open',
      () => DatabaseBootManager.status == DbBootStatus.success,
    );
    await until('server client', () => SupabaseService.isReady);
    await pumpFor(tester, const Duration(seconds: 3));
    FlutterError.onError = onFlutterError;
    PlatformDispatcher.instance.onError = onPlatformError;
  }

  /// The owner scope of `a`, `b` or `guest` once each account signed in.
  Map<String, String> get scopes => {
    ...(jsonDecode(file('trial_scopes').readAsStringSync()) as Map)
        .cast<String, String>(),
    'guest': ScopeService.guestScope,
  };

  /// Signs out whoever is there and makes [who] (`a`, `b`, `guest`) the user.
  Future<void> become(String who) async {
    if (ScopeService.currentUserId() != null) {
      await _auth.signOut();
      await until('signed out', () => ScopeService.currentUserId() == null);
      await pumpFor(tester, const Duration(seconds: 2));
    }
    if (who != 'guest') {
      final people = jsonDecode(await file('trial_people').readAsString());
      final user = await _auth.signInWithPassword(
        email: people[who] as String,
        password: people['password'] as String,
      );
      await until('$who is signed in', () {
        return ScopeService.currentUserId() == user!.id;
      });
      final known = file('trial_scopes');
      final scopes = known.existsSync()
          ? jsonDecode(known.readAsStringSync()) as Map
          : <String, Object?>{};
      await known.writeAsString(jsonEncode({...scopes, who: user!.id}));
    }
    // What follows a change of account runs behind the screen.
    await pumpFor(tester, const Duration(seconds: 4));
  }

  // ── The old store ───────────────────────────────────────────────────

  /// Every row of every table, and every box value that holds [marker].
  /// [closedBox] reads a box that is not open; without it those are skipped.
  Future<OldStore> dump({
    Future<Map<dynamic, dynamic>?> Function(String name)? closedBox,
  }) async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .get();
    final rows = <String, Object?>{};
    for (final t in tables) {
      final name = t.read<String>('name');
      rows[name] = [
        for (final r in await db.customSelect('SELECT * FROM "$name"').get())
          r.data,
      ];
    }
    // The boxes are asked from the disk, so that none is forgotten here.
    final boxes = <String, Object?>{};
    for (final name in await _boxesOnDisk()) {
      final entries = Hive.isBoxOpen(name)
          ? _open(name)
          : await closedBox?.call(name);
      boxes[name] = {
        for (final e in (entries ?? const <dynamic, dynamic>{}).entries)
          if (jsonEncode(plain(e.value)).contains(marker))
            '${e.key}': plain(e.value),
      };
    }
    return (rows: (plain(rows)! as Map).cast<String, Object?>(), boxes: boxes);
  }

  static Future<List<String>> _boxesOnDisk() async {
    final place = await getApplicationSupportDirectory();
    return {
      for (final f in place.listSync(recursive: true))
        if (f.path.endsWith('.hive'))
          f.path.split('/').last.replaceFirst('.hive', ''),
    }.toList()..sort();
  }

  static Map<dynamic, dynamic> _open(String name) {
    for (final box in <Box<dynamic> Function()>[
      () => Hive.box<dynamic>(name),
      () => Hive.box<Map>(name),
      () => Hive.box<String>(name),
    ]) {
      try {
        return box().toMap();
      } on HiveError catch (_) {}
    }
    return const {}; // a typed day summary: no invented word lies in one
  }

  // ── Hands and eyes ──────────────────────────────────────────────────

  Future<void> until(String what, bool Function() done) async {
    for (var i = 0; i < 300; i++) {
      if (done()) return;
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    fail('not reached within 60 seconds: $what');
  }

  /// Asks the host for a picture of the whole screen.
  Future<void> picture(String name) async {
    await pumpFor(tester, const Duration(milliseconds: 500));
    final request = file('trial_shot');
    await request.writeAsString(name, flush: true);
    await until('picture $name', () => !request.existsSync());
  }
}

typedef OldStore = ({Map<String, Object?> rows, Map<String, Object?> boxes});

/// [value] as plain JSON with sorted keys, so two dumps compare as text.
Object? plain(Object? value) => switch (value) {
  null || num() || bool() || String() => value,
  Map() => {
    for (final k in value.keys.toList()..sort((a, b) => '$a'.compareTo('$b')))
      '$k': plain(value[k]),
  },
  Iterable() => [for (final v in value) plain(v)],
  _ => '$value',
};
