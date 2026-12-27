// #576 P3: gün dönümünde HabitNotifier todayStatus/stats'ı yeniden hesaplar.
// Saat, zamanlayıcı üreticisi ve resume kancası enjekte edilir; gerçek süreye
// bağlı bekleme yoktur (yalnız koşullu, üst sınırlı yoklama).
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../helpers/test_box_cipher.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this.callback);
  final Duration duration;
  final void Function() callback;
  bool cancelled = false;
  bool fired = false;

  void fire() {
    fired = true;
    callback();
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled && !fired;

  @override
  int get tick => fired ? 1 : 0;
}

void main() {
  late Directory tempDir;
  late HabitRepository repo;
  late ProviderContainer container;
  late List<_FakeTimer> timers;
  late List<void Function()> resumeCallbacks;
  late List<bool> hookRemoved;
  // 2026-05-17 Pazar, 22:00.
  var fakeNow = DateTime(2026, 5, 17, 22);

  ProviderContainer makeContainer() => ProviderContainer(
    overrides: [
      habitRepositoryProvider.overrideWithValue(repo),
      habitClockProvider.overrideWithValue(() => fakeNow),
      habitMidnightTimerProvider.overrideWithValue((d, cb) {
        final t = _FakeTimer(d, cb);
        timers.add(t);
        return t;
      }),
      habitResumeHookProvider.overrideWithValue((onResume) {
        resumeCallbacks.add(onResume);
        final i = hookRemoved.length;
        hookRemoved.add(false);
        return () => hookRemoved[i] = true;
      }),
    ],
  );

  setUp(() async {
    fakeNow = DateTime(2026, 5, 17, 22);
    timers = [];
    resumeCallbacks = [];
    hookRemoved = [];
    tempDir = await Directory.systemTemp.createTemp('lifeos_habit_mid_');
    Hive.init(tempDir.path);
    useTestBoxCipher();
    repo = HabitRepository();
    await repo.ensureBoxOpen();
    container = makeContainer();
  });

  tearDown(() async {
    container.dispose();
    clearTestBoxCipher();
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  // Koşul sağlanana dek yoklar (sabit bekleme yok); üst sınırlı.
  Future<void> until(bool Function() cond) async {
    for (var i = 0; i < 400 && !cond(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(cond(), isTrue, reason: 'koşul zaman aşımına uğradı');
  }

  Future<String> startWithDoneToday(ProviderContainer c) async {
    final h = await repo.addHabit(Habit(name: 'Su iç'));
    await repo.toggleHabit(h.id, fakeNow);
    c.listen(habitProvider, (_, _) {});
    await until(() => !c.read(habitProvider).isLoading);
    return h.id;
  }

  test('zamanlayıcı bir sonraki gece yarısına kurulur', () async {
    await startWithDoneToday(container);
    expect(timers.last.duration, const Duration(hours: 2));
  });

  test(
    'gece yarısı zamanlayıcısı tetiklenince todayStatus false, stats yenilenir',
    () async {
      final id = await startWithDoneToday(container);
      var s = container.read(habitProvider);
      expect(s.todayStatus[id], isTrue);
      expect(s.stats[id]!.weekCompletions, 1);

      fakeNow = DateTime(2026, 5, 18, 0, 0, 0, 100); // Pazartesi, yeni hafta
      timers.last.fire();
      await until(() => container.read(habitProvider).todayStatus[id] == false);

      s = container.read(habitProvider);
      expect(s.stats[id]!.weekCompletions, 0);
      // Yeniden kuruldu: yeni etkin zamanlayıcı bir sonraki geceye.
      expect(timers.last.isActive, isTrue);
      expect(timers.where((t) => t.isActive), hasLength(1));
    },
  );

  test('arka plandan dönüşte gün değiştiyse yenilenir', () async {
    final id = await startWithDoneToday(container);
    expect(container.read(habitProvider).todayStatus[id], isTrue);

    // iOS Timer'ı askıya aldı: zamanlayıcı hiç tetiklenmedi, sabah döndü.
    fakeNow = DateTime(2026, 5, 18, 7);
    resumeCallbacks.last();
    await until(() => container.read(habitProvider).todayStatus[id] == false);
    expect(container.read(habitProvider).stats[id]!.weekCompletions, 0);
    expect(timers.where((t) => t.isActive), hasLength(1));
  });

  test('aynı gün resume gereksiz yükleme yapmaz', () async {
    final id = await startWithDoneToday(container);
    final before = container.read(habitProvider);
    // Yük sırasında repo'ya gizlice yazılırsa, yeniden yükleme olsaydı görünürdü.
    await repo.toggleHabit(id, fakeNow); // log kaldırıldı
    fakeNow = DateTime(2026, 5, 17, 23);
    resumeCallbacks.last();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      identical(container.read(habitProvider).todayStatus, before.todayStatus),
      isTrue,
    );
  });

  test('dispose zamanlayıcıyı iptal eder, dinleyiciyi kaldırır', () async {
    final c2 = makeContainer();
    await startWithDoneToday(c2);
    final t = timers.last;
    expect(t.isActive, isTrue);
    c2.dispose();
    expect(t.cancelled, isTrue);
    expect(hookRemoved.last, isTrue);
    // Sonradan tetiklense de state'e yazmaz / hata atmaz.
    t.fire();
    resumeCallbacks.last();
  });

  test(
    'invalidate ikinci zamanlayıcı kurmaz ve gün dönümünü kaçırmaz',
    () async {
      final id = await startWithDoneToday(container);
      container.invalidate(habitProvider);
      container.read(habitProvider);
      await until(() => !container.read(habitProvider).isLoading);
      expect(container.read(habitProvider).todayStatus[id], isTrue);
      expect(timers.where((t) => t.isActive), hasLength(1));
      expect(hookRemoved.where((r) => !r), hasLength(1));

      fakeNow = DateTime(2026, 5, 18);
      timers.last.fire();
      await until(() => container.read(habitProvider).todayStatus[id] == false);
      expect(timers.where((t) => t.isActive), hasLength(1));
    },
  );
}
