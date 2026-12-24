// LIFE-UI-08b — AI kapalıyken sohbet: tahlil değeri ve ilaç alındı. Kriz önce;
// değer/birim uydurulmaz; onaysız yazım yok; ağ/AI yok.
import 'dart:io';
import 'dart:typed_data';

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
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _FakeWrite implements HealthWriteRepository {
  final entries = <Map<String, dynamic>>[];
  @override
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry) async =>
      entries.add({...entry, 'id': entry['id'] ?? 'x${entries.length}'});
  @override
  Future<List<Map<String, dynamic>>> getBloodworkEntries() async => entries;
  @override
  Future<void> deleteBloodworkEntry(String id) async =>
      entries.removeWhere((e) => e['id'] == id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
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
  _Env(this.write, this.mem);
  final _FakeWrite write;
  final _Mem mem;
}

Future<_Env> _pump(
  WidgetTester tester, {
  bool ai = false,
  String lang = 'tr',
  AiParseService? parse,
}) async {
  final write = _FakeWrite();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => ai),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      healthWriteRepositoryProvider.overrideWithValue(write),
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
  return _Env(write, mem);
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

LocalHealthParse _p(String t) => parseLocalHealth(t, markers: _markers);

/// Uygulamada `HiveService.init` bu kutuyu sohbetten ÖNCE açar (açılamazsa
/// ilk ekran hata ekranıdır); silme, niyetini ilk adımdan önce buraya yazar.
/// Bellek kutusu: sahte zamanlı testte gerçek disk işi bitmez.
Future<void> _openSecureSettings() =>
    Hive.openBox<dynamic>('secure_settings', bytes: Uint8List(0));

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

    test(
      'tanınmayan biyobelirteç / kısa takma ad yanlış pozitifi → aday yok',
      () {
        expect(_p('xyzmarker 12').recognized, isFalse);
        expect(_p('alt 5 dakika').recognized, isFalse);
        expect(_p('alt 5 dakika').labs, isEmpty);
      },
    );

    test('doz/birim sızıntısı → soru, aday yok', () {
      for (final t in [
        'D vitamini 1000 IU',
        'demir 80 mg',
        'B12 1000 mcg',
        'HbA1c 38 mmol',
        'HbA1c 38 mmol/mol',
        'hemoglobin 135 g/L',
      ]) {
        final r = _p(t);
        expect(r.labs, isEmpty, reason: t);
        expect(r.labAsks.single.reason, LabAskReason.unitMismatch, reason: t);
      }
    });

    test('ilaç fiili/nesnesi → tahlil adayı da soru da yok', () {
      for (final t in [
        'D vitamini aldım',
        'demir hapı aldım',
        'kolesterol ilacı aldım',
        'took vitamin D',
        'taking iron',
        'metformin aldım',
      ]) {
        expect(_p(t).recognized, isFalse, reason: t);
      }
    });

    test('başkasının tahlili → aday yok', () {
      for (final t in [
        'annemin hemoglobini 9',
        'babamın ferritin 40',
        'my mother hemoglobin 9',
        'my wife ferritin 40 ng/ml',
        'eşimin TSH 2,1',
      ]) {
        expect(_p(t).recognized, isFalse, reason: t);
      }
    });

    test('aralık/tarih/sayaç → değer okunmaz', () {
      for (final t in [
        'ferritin 40-50',
        'hemoglobin 12.11.2025 13,5',
        'HbA1c 3 ayda bir',
        'LDL 2025-11-18 130',
        'ferritin 40/50',
      ]) {
        final r = _p(t);
        expect(r.labs, isEmpty, reason: t);
        expect(r.labAsks, isNotEmpty, reason: t);
      }
    });

    test('kalan metin korunur', () {
      final r = _p('hemoglobin 13,5 ve market 200 TL');
      expect(r.labs, hasLength(1));
      expect(r.rest, 'market 200 TL');
      expect(_p('hemoglobin 13,5').rest, '');
      expect(_p('ferritin 40 ng/ml, LDL 130').labs, hasLength(2));
    });

    test('olumsuz/geçmiş/gelecek → hedged', () {
      expect(_p('hemoglobin 13,5 değil').labs.single.hedged, isTrue);
      expect(_p('yarın ferritin 40 olacak').labs.single.hedged, isTrue);
      expect(_p('ferritin 40').labs.single.hedged, isFalse);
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

    // L2-053: olumsuz cümle yönlendiricide durur; kart da not da olmaz.
    testWidgets('olumsuz ifade: kart yok, not yok, "kaydedilmedi" yanıtı', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5 değil');
      expect(
        find.text(AppLocalizationsTr().routeNegationNotSaved),
        findsOneWidget,
      );
      expect(find.text('Onayla'), findsNothing);
      expect(e.write.entries, isEmpty);
      expect(e.mem.store.load(), isEmpty);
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

    testWidgets('ilaç fiili: tahlil kartı/sorusu yok, bekleyen not', (
      tester,
    ) async {
      final e = await _pump(tester);
      for (final t in [
        'D vitamini aldım',
        'demir hapı aldım',
        'kolesterol ilacı aldım',
      ]) {
        await _send(tester, t);
      }
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('değer ve birim net olmalı'), findsNothing);
      expect(e.write.entries, isEmpty);
      expect(e.mem.store.load(), hasLength(3));
    });

    testWidgets('annemin hemoglobini: kart yok, bekleyen not', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'annemin hemoglobini 9');
      expect(find.text('Onayla'), findsNothing);
      expect(e.write.entries, isEmpty);
      expect(e.mem.store.load(), hasLength(1));
    });

    for (final t in [
      'D vitamini 1000 IU',
      'demir 80 mg',
      'B12 1000 mcg',
      'HbA1c 38 mmol',
      'HbA1c 38 mmol/mol',
      'hemoglobin 135 g/L',
      'hemoglobin 135  g/L',
      'hemoglobin 135 (g/L)',
      'hemoglobin 135, g/L',
      'WBC 7500 /uL',
      'ferritin 40-50',
      'ferritin 40 - 50',
      'ferritin 40 ila 50',
      'ferritin 40 ile 50 arası',
      'ferritin 40 to 50',
      'ferritin between 40 and 50',
      'hemoglobin 12.11.2025 13,5',
      'HbA1c 3 ayda bir',
    ]) {
      testWidgets('"$t": soru, kart/yazım yok, gürültü yok', (tester) async {
        final e = await _pump(tester);
        await _send(tester, t);
        expect(find.text('Onayla'), findsNothing);
        expect(
          find.textContaining('değer ve birim net olmalı'),
          findsOneWidget,
        );
        expect(e.write.entries, isEmpty);
        expect(
          e.mem.store.load(),
          isEmpty,
          reason: 'artık parça bekleyen nota gitmez',
        );
      });
    }

    for (final t in [
      'D vitamini 1000 alıyorum',
      'demir 80 içiyorum',
      'D vitamini 5000 kullanmaya başladım',
      'D vitamini 3 damla',
      'demir 1 kapsül',
      'B12 1 ampul',
      'ablamın hemoglobini 9',
      'dedemin ferritin 40',
      'my partner hemoglobin 9',
    ]) {
      testWidgets('"$t": kart ve soru yok, bekleyen not', (tester) async {
        final e = await _pump(tester);
        await _send(tester, t);
        expect(find.text('Onayla'), findsNothing);
        expect(find.textContaining('değer ve birim net olmalı'), findsNothing);
        expect(e.write.entries, isEmpty);
        expect(e.mem.store.load(), hasLength(1));
      });
    }

    for (final t in [
      'hemoglobin 13,5',
      'HbA1c 5.4',
      'ferritin 40 ng/ml',
      'her gün hemoglobin 13,5 oldu',
    ]) {
      testWidgets('kontrol "$t": kart çıkar', (tester) async {
        final e = await _pump(tester);
        await _send(tester, t);
        expect(find.text('Onayla'), findsOneWidget);
        expect(e.write.entries, isEmpty);
      });
    }

    testWidgets('kalan metin kaybolmaz: tahlil kartı + harcama kartı', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5 ve market 200 TL');
      expect(find.text('Onayla'), findsNWidgets(2));
      expect(e.write.entries, isEmpty);
    });

    testWidgets('kalan tanınmayan metin bekleyen nota gider', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5, öğlen salata yedim');
      expect(find.text('Onayla'), findsOneWidget);
      expect(e.mem.store.load().single.text, contains('salata'));
    });

    testWidgets('aynı kartın iki kez onayı TEK yazım', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'hemoglobin 13,5');
      await tester.tap(find.text('Onayla'));
      await tester.tap(find.text('Onayla'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(e.write.entries, hasLength(1));
      expect(find.text('Onayla'), findsNothing);
    });

    testWidgets(
      'LIFE-UI-11: tahlil sil: kart, iptalde dokunmaz, onayda silinir',
      (tester) async {
        await _openSecureSettings();
        addTearDown(Hive.close);
        final e = await _pump(tester);
        await _send(tester, 'hemoglobin 13,5');
        await tester.tap(find.text('Onayla'));
        await tester.pumpAndSettle();
        expect(e.write.entries, hasLength(1));
        await _send(tester, 'son tahlil kaydını sil');
        expect(find.text('Sil'), findsOneWidget);
        expect(e.write.entries, hasLength(1)); // onaysız silinmez
        await _send(tester, 'iptal');
        expect(find.text('Sil'), findsNothing);
        expect(e.write.entries, hasLength(1));
        await _send(tester, 'son tahlil kaydını sil');
        await tester.tap(find.text('Sil'));
        await tester.pumpAndSettle();
        expect(e.write.entries, isEmpty);
      },
    );

    testWidgets(
      'L2-021: silme niyeti yazılamıyorsa kayıt durur, kullanıcıya "olmadı" '
      'denir, "silindi" denmez; depo dönünce aynı kart siler',
      (tester) async {
        addTearDown(Hive.close);
        final e = await _pump(tester);
        await _send(tester, 'hemoglobin 13,5');
        await tester.tap(find.text('Onayla'));
        await tester.pumpAndSettle();
        await _send(tester, 'son tahlil kaydını sil');
        await tester.tap(find.text('Sil')); // kutu kapalı, açılamıyor
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(tester.element(find.byType(ChatPage)))!;
        expect(e.write.entries, hasLength(1));
        // L2-036: silmenin kendi sözü ("hiçbir şey silinmedi"), yazmanınki değil.
        expect(find.textContaining(l.chatEraseNotStarted), findsOneWidget);
        expect(find.textContaining(l.chatDeletedOk), findsNothing);

        await _openSecureSettings();
        await tester.ensureVisible(find.text('Sil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sil'));
        await tester.pumpAndSettle();
        expect(e.write.entries, isEmpty);
        expect(find.textContaining(l.chatDeletedOk), findsOneWidget);
      },
    );

    testWidgets('kriz metni sağlık ayrıştırmasına girmez', (tester) async {
      final e = await _pump(tester);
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
  });
}
