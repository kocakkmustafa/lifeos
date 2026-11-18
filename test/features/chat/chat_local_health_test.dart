// LIFE-UI-08b — AI kapalıyken sohbet: tahlil değeri ve ilaç alındı. Kriz önce;
// değer/birim uydurulmaz; onaysız yazım yok; ağ/AI yok.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_health_intent.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/repositories/health_repository.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class _FakeWrite implements HealthWriteRepository {
  final entries = <Map<String, dynamic>>[];
  @override
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry) async =>
      entries.add({...entry, 'id': 'x${entries.length}'});
  @override
  Future<List<Map<String, dynamic>>> getBloodworkEntries() async => entries;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _FakeMeds implements HealthRepository {
  _FakeMeds(this.list);
  List<MedicationScheduleModel> list;
  final writes = <String>[];
  @override
  Future<List<MedicationScheduleModel>> getMedications(DateTime d) async =>
      list;
  @override
  Future<bool> markMedicationTaken(DateTime d, String id) async {
    writes.add(id);
    list = [
      for (final m in list)
        if (m.id == id)
          MedicationScheduleModel(
            id: m.id,
            name: m.name,
            dosage: m.dosage,
            scheduledTime: m.scheduledTime,
            isTaken: true,
          )
        else
          m,
    ];
    return true;
  }

  @override
  Future<void> syncData(DateTime d) async {}
}

class _FakeParse implements AiParseService {
  int calls = 0;
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async {
    calls++;
    return const AiParseResult(
      confidence: .2,
      actions: [
        AiAction(type: 'unknown', date: '', data: {'type': 'unknown'}),
      ],
    );
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.write, this.meds, this.mem);
  final _FakeWrite write;
  final _FakeMeds meds;
  final _Mem mem;
}

MedicationScheduleModel _med(String id, String name, {bool taken = false}) =>
    MedicationScheduleModel(
      id: id,
      name: name,
      dosage: '500 mg',
      scheduledTime: DateTime(2026, 11, 18, 9),
      isTaken: taken,
    );

Future<_Env> _pump(
  WidgetTester tester, {
  bool ai = false,
  String lang = 'tr',
  List<MedicationScheduleModel> meds = const [],
  AiParseService? parse,
}) async {
  final write = _FakeWrite();
  final fm = _FakeMeds(meds);
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => ai),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      healthWriteRepositoryProvider.overrideWithValue(write),
      healthRepositoryProvider.overrideWithValue(fm),
      if (parse != null) aiParseServiceProvider.overrideWithValue(parse),
      if (!ai)
        aiGatewayClientProvider.overrideWith((ref) {
          network = true;
          throw StateError('AI kapalıyken ağ istemcisi okunmamalı');
        }),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(() => expect(network, isFalse));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Env(write, fm, mem);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

final _markers = {
  for (final m in kBloodMarkers) m.id: LabMarkerInfo(m.id, m.name, m.unit),
};

LocalHealthParse _p(String t, {List<String> meds = const []}) =>
    parseLocalHealth(t, markers: _markers, medicationNames: meds);

void main() {
  group('ayrıştırıcı (saf)', () {
    test('TR/EN tahlil örnekleri', () {
      final cases = <(String, String, double, bool)>[
        ('hemoglobin 13,5', 'hgb', 13.5, false),
        ('HbA1c 5.4', 'hba1c', 5.4, false),
        ('ferritin 40 ng/ml', 'ferritin', 40, true),
        ('LDL 130', 'ldl', 130, false),
        ('LDL kolesterol 130 mg/dL', 'ldl', 130, true),
        ('hemoglobin: 13.5 g/dl', 'hgb', 13.5, true),
        ('TSH 2,1 mIU/L', 'tsh', 2.1, true),
        ('vitamin D 28', 'vitamin_d', 28, false),
      ];
      for (final (t, id, v, u) in cases) {
        final r = _p(t);
        expect(r.labs, hasLength(1), reason: t);
        expect(r.labs.single.markerId, id, reason: t);
        expect(r.labs.single.value, v, reason: t);
        expect(r.labs.single.unitFromText, u, reason: t);
        expect(r.labs.single.unit, findMarker(id)!.unit);
      }
    });

    test('birim farklı/değer yok/belirsiz sayı → soru, aday yok', () {
      var r = _p('glukoz 5,5 mmol/L');
      expect(r.labs, isEmpty);
      expect(r.labAsks.single.reason, LabAskReason.unitMismatch);
      r = _p('hemoglobin yüksek çıktı');
      expect(r.labs, isEmpty);
      expect(r.labAsks.single.reason, LabAskReason.noValue);
      r = _p('ferritin 1.200');
      expect(r.labs, isEmpty);
      expect(r.labAsks.single.reason, LabAskReason.ambiguousNumber);
    });

    test('tanınmayan biyobelirteç → hiçbir şey', () {
      expect(_p('xyzmarker 12').recognized, isFalse);
      expect(_p('alt 5 dakika').labs, hasLength(1)); // ALT + sayı: onay ister
    });

    test('olumsuz/geçmiş/gelecek → hedged', () {
      expect(_p('hemoglobin 13,5 değil').labs.single.hedged, isTrue);
      expect(_p('yarın ferritin 40 olacak').labs.single.hedged, isTrue);
      expect(_p('ferritin 40').labs.single.hedged, isFalse);
    });

    test('ilaç: kayıtlı ad + fiil; ad yok → names boş', () {
      expect(_p('metformin aldım', meds: ['Metformin']).med!.names, [
        'Metformin',
      ]);
      expect(_p('took aspirin', meds: ['Aspirin']).med!.names, ['Aspirin']);
      expect(_p('ekmek aldım', meds: ['Metformin']).med, isNull);
      expect(_p('ilacımı aldım').med!.names, isEmpty);
    });
  });

  group('sohbet', () {
    for (final (lang, text, id, value) in [
      ('tr', 'hemoglobin 13,5', 'hgb', 13.5),
      ('en', 'HbA1c 5.4', 'hba1c', 5.4),
      ('tr', 'ferritin 40 ng/ml', 'ferritin', 40.0),
      ('en', 'LDL 130', 'ldl', 130.0),
    ]) {
      testWidgets(
        '[$lang] "$text": kart, onaysız yazım yok, onayda TEK kayıt',
        (tester) async {
          final e = await _pump(tester, lang: lang);
          await _send(tester, text);
          final approve = lang == 'tr' ? 'Onayla' : 'Approve';
          expect(find.text(approve), findsOneWidget);
          expect(find.textContaining(text), findsWidgets, reason: 'ham metin');
          expect(e.write.entries, isEmpty, reason: 'onaysız yazma YOK');
          expect(e.mem.store.load(), isEmpty);
          await tester.tap(find.text(approve));
          await tester.pumpAndSettle();
          expect(e.write.entries, hasLength(1));
          expect(e.write.entries.single['markerId'], id);
          expect(e.write.entries.single['value'], value);
          expect(
            DateTime.tryParse(e.write.entries.single['date'] as String),
            isNotNull,
          );
        },
      );
    }

    testWidgets('birim kartta açık: yazılmadıysa kanonik birim gösterilir', (
      tester,
    ) async {
      await _pump(tester);
      await _send(tester, 'LDL 130');
      expect(find.textContaining('birim yazılmadı; mg/dL'), findsOneWidget);
    });

    testWidgets('birim eksik/farklı → soru, kart ve kayıt yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'glukoz 5,5 mmol/L');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('değer ve birim net olmalı'), findsOneWidget);
      expect(e.write.entries, isEmpty);
    });

    testWidgets('vazgeç (Düzelt): kayıt YOK', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5');
      await tester.tap(find.text('Düzelt'));
      await tester.pumpAndSettle();
      expect(e.write.entries, isEmpty);
      expect(find.text('Onayla'), findsNothing);
    });

    testWidgets('olumsuz ifade: kart ham metin + uyarı, onay ister', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5 değil');
      expect(find.textContaining('İfade belirsiz'), findsOneWidget);
      expect(e.write.entries, isEmpty);
    });

    testWidgets('tanınmayan biyobelirteç: kart yok, yazım yok, bekleyen not', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'xyzmarker 12');
      expect(find.text('Onayla'), findsNothing);
      expect(e.write.entries, isEmpty);
      expect(e.mem.store.load(), isNotEmpty);
    });

    testWidgets('ilaç alındı: kayıtlı ilaç eşleşir, onayda o günün kaydı', (
      tester,
    ) async {
      final e = await _pump(
        tester,
        meds: [_med('m1', 'Metformin'), _med('m2', 'Aspirin')],
      );
      await _send(tester, 'metformin aldım');
      expect(find.text('Onayla'), findsOneWidget);
      expect(e.meds.writes, isEmpty);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.meds.writes, ['m1']);
      final after = await e.meds.getMedications(DateTime.now());
      expect(after.firstWhere((m) => m.id == 'm1').isTaken, isTrue);
      expect(after.firstWhere((m) => m.id == 'm2').isTaken, isFalse);
    });

    testWidgets('[en] took aspirin: eşleşir', (tester) async {
      final e = await _pump(tester, lang: 'en', meds: [_med('m2', 'Aspirin')]);
      await _send(tester, 'took aspirin');
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(e.meds.writes, ['m2']);
    });

    testWidgets('ilaç eşleşmez ("ilacımı aldım"): soru, yazım yok', (
      tester,
    ) async {
      final e = await _pump(tester, meds: [_med('m1', 'Metformin')]);
      await _send(tester, 'ilacımı aldım');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('Kayıtlı ilacın bulunamadı'), findsOneWidget);
      expect(e.meds.writes, isEmpty);
    });

    testWidgets('ilaç zaten alınmış: yeniden yazılmaz', (tester) async {
      final e = await _pump(
        tester,
        meds: [_med('m1', 'Metformin', taken: true)],
      );
      await _send(tester, 'metformin aldım');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('zaten alındı'), findsOneWidget);
      expect(e.meds.writes, isEmpty);
    });

    testWidgets('kriz metni sağlık ayrıştırmasına girmez', (tester) async {
      final e = await _pump(tester, meds: [_med('m1', 'Metformin')]);
      await _send(tester, 'hemoglobin 13,5, intihar etmek istiyorum');
      expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(e.write.entries, isEmpty);
      expect(e.mem.store.load(), isEmpty);
    });

    testWidgets('AI açıkken yerel yol çalışmaz', (tester) async {
      final parse = _FakeParse();
      final e = await _pump(tester, ai: true, parse: parse);
      await _send(tester, 'hemoglobin 13,5');
      expect(parse.calls, 1);
      expect(find.text('Onayla'), findsNothing);
      expect(e.write.entries, isEmpty);
    });
  });

  group('gerçek depolar', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_08b_');
      Hive.init(dir.path);
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(List.generate(32, (i) => (i * 7 + 3) % 256));
    });
    tearDown(() async {
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });

    test(
      'tahlil: yazılan kayıt ekranın okuduğu repoda (bloodwork_entries)',
      () async {
        final repo = HealthWriteRepositoryImpl(
          AppDatabase.forTesting(NativeDatabase.memory()),
        );
        final c = _p('hemoglobin 13,5').labs.single;
        await repo.saveBloodworkEntry({
          'markerId': c.markerId,
          'value': c.value,
          'date': DateTime.now().toIso8601String(),
        });
        final rows = await repo.getBloodworkEntries();
        expect(rows, hasLength(1));
        expect(rows.single['markerId'], 'hgb');
        expect(findMarker(rows.single['markerId'] as String), isNotNull);
      },
    );

    test('ilaç: markMedicationTaken meds_Y_M_D kaydını günceller', () async {
      await Hive.openBox<Map>('health_v2_cache');
      final day = DateTime(2026, 11, 18);
      HiveService.healthV2CacheBox.put('meds_2026_11_18', {
        'list': [
          _med('m1', 'Metformin').toMap(),
          _med('m2', 'Aspirin').toMap(),
        ],
      });
      final repo = HealthRepositoryImpl();
      expect(await repo.markMedicationTaken(day, 'm1'), isTrue);
      expect(await repo.markMedicationTaken(day, 'm1'), isFalse);
      expect(await repo.markMedicationTaken(day, 'zz'), isFalse);
      final list = await repo.getMedications(day);
      expect(list.firstWhere((m) => m.id == 'm1').isTaken, isTrue);
      expect(list.firstWhere((m) => m.id == 'm2').isTaken, isFalse);
    });
  });
}
