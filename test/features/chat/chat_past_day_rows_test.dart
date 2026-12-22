// L2-036-R1 — geçmiş günün ruh hâli sorulmadan değişmez, geri alma eskisini
// getirir; tahlil değeri söylenen güne yazılır. Beyin yolu üretimdekiyle aynı.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../support/capture_world.dart';
import '../../support/memory_erase_intents.dart';

const _yesterday = '2026-12-21';
const _today = '2026-12-22';
const _ask = 'Şu değişikliği yapmamı onaylıyor musun?';

class _Labs implements HealthWriteRepository {
  final entries = <Map<String, dynamic>>[];
  @override
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry) async =>
      entries.add(entry);
  @override
  Future<List<Map<String, dynamic>>> getBloodworkEntries() async => entries;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Env {
  final brain = InMemoryBrainRepository();
  final labs = _Labs();
  Object? notes;

  late final moods = MoodBrainController(
    BrainService(repo: brain, index: InMemorySemanticIndex()),
  );

  Future<Object?> mood(String day) async =>
      (await brain.cellById('mood:$day'))?.data['value'];
  String day(int i) => '${labs.entries[i]['date']}'.substring(0, 10);
}

Future<_Env> _pump(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  final env = _Env();
  final container = ProviderContainer(
    overrides: [
      ...overrides,
      clockProvider.overrideWithValue(
        FixedClock(DateTime(2026, 12, 22, 14, 30)),
      ),
      aiAvailableProvider.overrideWith((ref) async => false),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async => 'TRY'),
      brainServiceProvider.overrideWithValue(
        BrainService(repo: env.brain, index: InMemorySemanticIndex()),
      ),
      captureCandidateStoreProvider.overrideWithValue(
        CaptureWorld().candidates,
      ),
      healthWriteRepositoryProvider.overrideWithValue(env.labs),
      // Depolar üretimdeki; yalnız kalıcı niyet (şifreli kutu) bellekte.
      captureRecordEraserProvider.overrideWith(
        (ref) => CaptureRecordEraser(
          ref.watch(captureEraseStoresProvider),
          intents: MemoryEraseIntents(),
        ),
      ),
      chatPendingStoreProvider.overrideWithValue(
        ChatPendingStore(
          read: (_) => env.notes,
          write: (_, v) async => env.notes = v,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final f = find.text(label).first;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Seçicinin geçici klasöre koyduğu kopya, eklentinin verdiği adla.
File _pickedCopy() {
  final dir = Directory.systemTemp.createTempSync('chat_photo');
  final before = PathProviderPlatform.instance;
  PathProviderPlatform.instance = _Cache(dir.path);
  addTearDown(() {
    PathProviderPlatform.instance = before;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  return File('${dir.path}/image_picker_a.jpg')..writeAsBytesSync([1]);
}

class _Cache extends PathProviderPlatform {
  _Cache(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

class _Photos implements PhotoCaptureService {
  _Photos(this.path);
  final FutureOr<String> path;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> takePhoto() async => path;
  @override
  Future<String?> pickFromGallery() async => path;
}

void main() {
  testWidgets('seçilen fotoğrafın kopyası sohbet kapanınca silinir', (
    tester,
  ) async {
    final file = _pickedCopy();
    await _pump(
      tester,
      overrides: [
        photoCaptureServiceProvider.overrideWithValue(_Photos(file.path)),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('chat-plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();
    expect(file.existsSync(), isTrue, reason: 'sohbette hâlâ görünür');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && file.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(file.existsSync(), isFalse);
  });

  testWidgets('seçici açıkken hesap değişti: fotoğraf görünmez, silinir', (
    tester,
  ) async {
    final file = _pickedCopy();
    final picked = Completer<String>();
    await _pump(
      tester,
      overrides: [
        photoCaptureServiceProvider.overrideWithValue(_Photos(picked.future)),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('chat-plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();
    await BackupLifecycle.wipe(() async {});
    await tester.pumpAndSettle();
    picked.complete(file.path);
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate((w) => w is Image && w.image is FileImage),
      findsNothing,
    );
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && file.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(file.existsSync(), isFalse);
  });

  test('geçici klasör dışındaki fotoğrafa dokunulmaz', () async {
    final dir = Directory('build').createTempSync('user_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/image_picker_a.jpg')..writeAsBytesSync([1]);
    await AppTempFiles.deleteAfterUse(file.absolute.path);
    expect(file.existsSync(), isTrue);
  });

  group('geçmiş günün ruh hâli', () {
    testWidgets('sorulmadan değişmez; geri alma eskisini getirir', (
      tester,
    ) async {
      final env = await _pump(tester);
      await env.moods.submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          date: DateTime(2026, 12, 21),
          factors: const ['iş'],
          note: 'iyi gündü',
        ),
      );
      final old = (await env.brain.cellById('mood:$_yesterday'))!.data;

      await _send(tester, 'dün ruh halim 2');
      await _tap(tester, 'Onayla');
      expect(await env.mood(_yesterday), 4, reason: 'önce sorulur');
      expect(find.text(_ask), findsOneWidget);
      expect(find.textContaining('→ 2'), findsOneWidget);

      await _tap(tester, 'Değiştir');
      expect(await env.mood(_yesterday), 2);
      expect(
        (await env.brain.cellById('mood:$_yesterday'))!.data['note'],
        'iyi gündü',
      );

      await _send(tester, 'son ruh hâli kaydını sil');
      await _tap(tester, 'Sil');
      expect((await env.brain.cellById('mood:$_yesterday'))!.data, old);
    });

    testWidgets('eski kayıt yoksa ya da değer aynıysa sorulmaz', (
      tester,
    ) async {
      final env = await _pump(tester);
      await _send(tester, 'dün ruh halim 4');
      await _tap(tester, 'Onayla');
      expect(await env.mood(_yesterday), 4);
      await _send(tester, 'dün ruh halim 4');
      await _tap(tester, 'Onayla');
      expect(find.text(_ask), findsNothing);
      expect(await env.mood(_yesterday), 4);
    });

    testWidgets('bugün: sorulmadan güncellenir, geri alma eskisini getirir', (
      tester,
    ) async {
      final env = await _pump(tester);
      await _send(tester, 'ruh halim 4');
      await _tap(tester, 'Onayla');
      await _send(tester, 'ruh halim 2');
      await _tap(tester, 'Onayla');
      expect(find.text(_ask), findsNothing);
      expect(await env.mood(_today), 2);
      await _send(tester, 'son ruh hâli kaydını sil');
      await _tap(tester, 'Sil');
      expect(await env.mood(_today), 4);
    });
  });

  group('tahlil değeri', () {
    for (final (text, day) in [
      ('dün hemoglobin 13,5', _yesterday),
      ('dün, hemoglobin 13,5', _yesterday),
      ('3 gün önce HbA1c 5.7', '2026-12-19'),
      ('HbA1c 5.7', _today),
      ('hemoglobin 13,5', _today),
    ]) {
      testWidgets('"$text" → $day', (tester) async {
        final env = await _pump(tester);
        await _send(tester, text);
        if (day == _yesterday) {
          expect(find.textContaining('21 Ara 2026'), findsOneWidget);
        }
        // Kartta tek gün yazar; sabit "bugün" yoktur.
        expect(find.textContaining('bugün'), findsNothing);
        await _tap(tester, 'Onayla');
        expect(env.day(0), day);
        expect(env.notes, isNull, reason: 'gün sözcüğü nota düşmez');
      });
    }

    testWidgets('sorulan değerin günü de saklanır', (tester) async {
      final env = await _pump(tester);
      await _send(tester, 'dün hemoglobin baktırdım');
      await _send(tester, 'hemoglobin 13,5');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(env.labs.entries, isEmpty);
      await _tap(tester, 'Tarih seçin');
      await tester.tap(find.text('21'));
      await _tap(tester, 'Tamam');
      await _tap(tester, 'Onayla');
      expect(env.day(0), _yesterday);
      // Yanıtlandı: sonraki günsüz değer bugündür.
      await _send(tester, 'hemoglobin 14');
      expect(find.textContaining('tarih gerekli'), findsNothing);
      await _tap(tester, 'Onayla');
      expect(env.day(1), _today);
    });

    testWidgets('iki değer, tek gün: gün sözcüğü nota düşmez', (tester) async {
      final env = await _pump(tester);
      await _send(tester, 'dün, hemoglobin 13,5 ve ferritin 40');
      await _tap(tester, 'Onayla');
      await _tap(tester, 'Onayla');
      expect([env.day(0), env.day(1)], [_yesterday, _yesterday]);
      expect(env.notes, isNull);
    });

    testWidgets('çözülemeyen gün sorulur', (tester) async {
      final env = await _pump(tester);
      await _send(tester, 'geçen hafta hemoglobin 13,5');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(env.labs.entries, isEmpty);
      await _tap(tester, 'Tarih seçin');
      await tester.tap(find.text('15'));
      await _tap(tester, 'Tamam');
      await _tap(tester, 'Onayla');
      expect(env.day(0), '2026-12-15');
    });
  });

  // L2-054-R1 — "Düzelt" mesajın tamamını geri yazınca onaylanmış kayıt ikinci
  // kez yazılabiliyordu.
  group('Düzelt onaylanmış kaydı yeniden göndermez', () {
    for (final (text, box) in [
      ('dün ruh halim 4 ve hemoglobin 13,5', 'dün hemoglobin 13,5'),
      ('dün hemoglobin 13,5 ve ferritin 40', 'dün ferritin 40'),
      ('dün, hemoglobin 13,5 ve ferritin 40', '2026-12-21 ferritin 40'),
    ]) {
      testWidgets(text, (tester) async {
        final env = await _pump(tester);
        await _send(tester, text);
        final moodFirst = text.contains('ruh');
        // Düzeltilecek kart dışındakini onayla.
        final approve = find.text('Onayla');
        await tester.ensureVisible(approve.at(moodFirst ? 1 : 0));
        await tester.pumpAndSettle();
        await tester.tap(approve.at(moodFirst ? 1 : 0));
        await tester.pumpAndSettle();
        await _tap(tester, 'Düzelt');
        final field = tester.widget<TextField>(
          find.byKey(const ValueKey('chat-input')),
        );
        expect(field.controller!.text, box);

        await tester.tap(find.byKey(const ValueKey('chat-send')));
        await tester.pumpAndSettle();
        expect(find.text('Onayla'), findsOneWidget);
        expect(
          env.labs.entries.where((e) => e['markerId'] == 'hgb'),
          hasLength(moodFirst ? 0 : 1),
        );
      });
    }

    testWidgets('tek kayıtlı mesaj eskisi gibi tamamıyla döner', (
      tester,
    ) async {
      await _pump(tester);
      await _send(tester, 'hemoglobin 13,5 ölçtüm');
      await _tap(tester, 'Düzelt');
      final field = tester.widget<TextField>(
        find.byKey(const ValueKey('chat-input')),
      );
      expect(field.controller!.text, 'hemoglobin 13,5 ölçtüm');
    });
  });
}
