import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:lifeos/core/rust/rust_core.dart';
import 'package:lifeos/core/storage/hive_service.dart';

const _short = Duration(milliseconds: 50);
const _secret = 'market 1500 TL';

Future<void> _ok(String _) async {}

void main() {
  late List<String> log;
  setUp(() => log = []);

  String answer(RustCore core) =>
      core.use(rust: () => 'rust', dart: () => 'dart');

  group('real loader', () {
    test('missing library: Dart code, reason in the log', () async {
      final core = RustCore(
        library: '/no-such-dir/liblifeos_rust.so',
        log: log.add,
      );
      expect(await core.start(), RustCoreState.notLoaded);
      expect(answer(core), 'dart');
      expect(log, [
        'Rust core not in use, Dart code active: notLoaded (ArgumentError)',
      ]);
    });

    test('damaged library', () async {
      final dir = Directory.systemTemp.createTempSync('rust_core');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/liblifeos_rust.so')
        ..writeAsBytesSync(List.filled(4096, 7));
      final core = RustCore(library: file.path, log: log.add);
      expect(await core.start(), RustCoreState.notLoaded);
      expect(answer(core), 'dart');
      expect(log.single, isNot(contains(dir.path)));
    });

    test('a library without our bridge is the wrong version', () async {
      final core = RustCore(
        library: Platform.isMacOS ? '/usr/lib/libSystem.B.dylib' : 'libc.so.6',
        log: log.add,
      );
      expect(await core.start(), RustCoreState.wrongVersion);
      expect(answer(core), 'dart');
      expect(log, hasLength(1));
    });

    test('a platform without a library is no failure', () async {
      final core = RustCore(log: log.add);
      expect(await core.start(), RustCoreState.unsupported);
      expect(answer(core), 'dart');
      expect(log, isEmpty);
    });
  });

  test('another version', () async {
    final core = RustCore(
      library: 'x',
      preload: _ok,
      connect: (_) async =>
          throw const RustCoreException(RustCoreState.wrongVersion, StateError),
      log: log.add,
    );
    expect(await core.start(), RustCoreState.wrongVersion);
    expect(answer(core), 'dart');
    expect(log.single, contains('wrongVersion (StateError)'));
  });

  test('loading hangs: gives up and never touches the bridge', () async {
    var connected = false;
    final hang = Completer<void>();
    final core = RustCore(
      library: 'x',
      limit: _short,
      preload: (_) => hang.future,
      connect: (_) async => connected = true,
      log: log.add,
    );
    final started = core.start();
    expect(core.state, RustCoreState.starting);
    expect(answer(core), 'dart', reason: 'the app does not wait');
    expect(await started, RustCoreState.timeout);

    hang.complete();
    await pumpEventQueue();
    expect(connected, isFalse);
    expect(core.state, RustCoreState.timeout, reason: 'final for this run');
    expect(log, hasLength(1));
  });

  test('an asynchronous bridge start that never ends', () async {
    final core = RustCore(
      library: 'x',
      limit: _short,
      preload: _ok,
      connect: (_) => Completer<void>().future,
      log: log.add,
    );
    expect(await core.start(), RustCoreState.timeout);
    expect(answer(core), 'dart');
  });

  test('unknown error: no content in the log', () async {
    final core = RustCore(
      library: 'x',
      preload: _ok,
      connect: (_) async => throw const FormatException(_secret),
      log: log.add,
    );
    expect(await core.start(), RustCoreState.failed);
    expect(log.single, contains('failed (FormatException)'));
    expect(log.single, isNot(contains(_secret)));
  });

  test('a broken log does not break the start', () async {
    final core = RustCore(
      library: 'x',
      preload: _ok,
      connect: (_) async => throw StateError('x'),
      log: (_) => throw StateError('log'),
    );
    expect(await core.start(), RustCoreState.failed);
    expect(answer(core), 'dart');
  });

  test('called twice: one attempt, one answer', () async {
    var attempts = 0;
    final core = RustCore(
      library: 'x',
      preload: _ok,
      connect: (_) async => attempts++,
      log: log.add,
    );
    final states = await Future.wait([core.start(), core.start()]);
    expect(states, [RustCoreState.ready, RustCoreState.ready]);
    expect(await core.start(), RustCoreState.ready);
    expect(attempts, 1);
  });

  test('ready: Rust answers; a failing call falls back to Dart', () async {
    final core = RustCore(
      library: 'x',
      preload: _ok,
      connect: _ok,
      log: log.add,
    );
    expect(answer(core), 'dart', reason: 'before the start');
    await core.start();
    expect(answer(core), 'rust');
    expect(log, isEmpty);

    for (var i = 0; i < 3; i++) {
      final got = core.use<String>(
        rust: () => throw const FormatException(_secret),
        dart: () => 'dart',
      );
      expect(got, 'dart');
    }
    expect(log, ['Rust call failed, Dart result used (FormatException)']);
  });

  test('running: only a core that is ready', () async {
    final failed = RustCore(
      library: 'x',
      preload: _ok,
      connect: (_) async => throw StateError('x'),
    );
    await failed.start();
    expect(RustCore.running, isNot(same(failed)));

    final ready = RustCore(library: 'x', preload: _ok, connect: _ok);
    final started = ready.start();
    expect(RustCore.running, isNot(same(ready)));
    await started;
    expect(RustCore.running, same(ready));
    expect(ready.library, 'x');
  });

  test('a helper that cannot open the library says so', () async {
    final core = RustCore.inHelper('/no-such-dir/x.so', log: log.add);
    expect(await core.start(), RustCoreState.notLoaded);
    expect(answer(core), 'dart');
    expect(log, hasLength(1));
  });

  group('provider', () {
    late Directory dir;
    late ProviderContainer container;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('rust_core_log');
      container = ProviderContainer();
    });
    tearDown(() async {
      container.dispose();
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    List<Map<String, dynamic>> kept() => HiveService.getRecentLogs(
      50,
    ).where((e) => e['tag'] == 'rust_core').toList();

    test(
      'a reason found before the storage opens is kept in the log',
      () async {
        final core = container.read(rustCoreProvider);
        expect(await core.start(), RustCoreState.unsupported);
        expect(HiveService.isInitialized, isFalse);
        core.log!('early');
        await HiveService.initForTesting(dir.path);

        await Future<void>.delayed(kRustCoreLogRetry * 2);
        expect(kept(), hasLength(1));
        expect(kept().single['message'], 'early');
        expect(kept().single['level'], 'warn');

        core.log!('late');
        await pumpEventQueue();
        expect(kept().map((e) => e['message']), ['late', 'early']);
      },
    );
  });

  test('provider: rebuilt after an erase, late reasons are dropped', () async {
    final container = ProviderContainer();
    final started = <RustCore>[];
    container.listen(
      rustCoreProvider,
      (_, core) => started.add(core..start()),
      fireImmediately: true,
    );
    container.invalidate(rustCoreProvider);
    await container.pump();
    expect(started, hasLength(2));
    expect(started.last.state, isNot(RustCoreState.idle));

    started.first.log!('late');
    container.dispose();
    started.last.log!('late');
    await Future<void>.delayed(kRustCoreLogRetry * 1.5);
  });

  test('preload really loads, and says so when it does not', () {
    expect(
      preloadLibrary(
        Platform.isMacOS ? '/usr/lib/libSystem.B.dylib' : 'libc.so.6',
      ),
      isTrue,
    );
    expect(preloadLibrary('/no-such-dir/liblifeos_rust.so'), isFalse);
  });

  test('main starts the core after the first frame, not before', () {
    final source = File('lib/main.dart').readAsStringSync();
    final start = source.indexOf('(_, core) => unawaited(core.start())');
    final frame = source.indexOf('waitUntilFirstFrameRasterized');
    expect(frame, greaterThan(source.indexOf('runApp(\n      Uncontrolled')));
    expect(start, greaterThan(frame));
  });
}
