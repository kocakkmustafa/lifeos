// L2-036-R1 — sohbet kaydı söylenen güne yazılır: "dün" bugüne yazılmaz, onay
// kartı günü gösterir, çözülemeyen gün sessizce bugün sayılmaz (kullanıcı seçer).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/capture_world.dart';

final _now = DateTime(2026, 12, 22, 14, 30); // salı

class _AiParse implements AiParseService {
  _AiParse(this.date);
  final String date;
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async => AiParseResult(
    confidence: 1,
    actions: [
      AiAction(
        type: 'health_log',
        date: date,
        data: const {'type': 'health_log', 'water_ml': 500},
      ),
    ],
  );
}

Future<CaptureWorld> _pump(
  WidgetTester tester, {
  DateTime? now,
  String lang = 'tr',
  String code = 'TRY',
  AiParseService? ai,
}) async {
  final world = CaptureWorld();
  Object? notes;
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(now ?? _now)),
      aiAvailableProvider.overrideWith((ref) async => ai != null),
      if (ai != null) aiParseServiceProvider.overrideWithValue(ai),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async => code),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: world.candidates,
          legacy: QuickCaptureApplyService(world),
        ),
      ),
      captureRecordEraserProvider.overrideWithValue(CaptureRecordEraser(world)),
      chatPendingStoreProvider.overrideWithValue(
        ChatPendingStore(read: (_) => notes, write: (_, v) async => notes = v),
      ),
    ],
  );
  addTearDown(container.dispose);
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
  return world;
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _tap(
  WidgetTester tester,
  String label, {
  bool last = false,
}) async {
  final f = last ? find.text(label).last : find.text(label).first;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

String _k(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Dünyaya yazılmış her kaydın günü (finans, sağlık, beyin hücresi).
Future<Set<String>> _days(CaptureWorld w) async => {
  for (final e in w.finance) _k(e.date),
  for (final e in w.health) _k(e.date),
  for (final c in await w.brain.queryCells()) _k(c.occurredAt),
};

void main() {
  const yesterday = '2026-12-21';
  const today = '2026-12-22';

  for (final (lang, text) in [
    ('tr', 'dün 50 lira harcadım'),
    ('tr', 'dün maaş 30000 TL yattı'),
    ('tr', 'dün 500 ml su içtim'),
    ('tr', 'dün 7 saat uyudum'),
    ('tr', 'dün ruh halim 4'),
    ('en', 'spent 50 TL yesterday'),
    ('en', 'income 500 yesterday'),
    ('en', 'drank 500 ml water yesterday'),
    ('en', 'yesterday I slept 7 hours'),
    ('en', 'mood 4 yesterday'),
  ]) {
    testWidgets('[$lang] "$text" → düne yazılır, kart dünü gösterir', (
      tester,
    ) async {
      final w = await _pump(tester, lang: lang);
      await _send(tester, text);
      expect(
        find.textContaining(lang == 'tr' ? '21 Ara 2026' : 'Dec 21, 2026'),
        findsOneWidget,
      );
      expect(await w.empty, isTrue, reason: 'onaysız yazım yok');
      await _tap(tester, lang == 'tr' ? 'Onayla' : 'Approve');
      expect(await _days(w), {yesterday});
      final saved = (await w.candidates.confirmedFor(captureOwner)).single;
      expect(saved.dateKey, yesterday);
      expect(
        saved.provenance.createdAt,
        _now,
        reason: 'kayıt anı olay gününden ayrıdır',
      );
      expect(saved.raw, text);
    });
  }

  testWidgets('beyin hücresi kimliği söylenen günü taşır', (tester) async {
    final w = await _pump(tester);
    await _send(tester, 'dün ruh halim 4');
    await _tap(tester, 'Onayla');
    expect(await w.brain.cellById('mood:$yesterday'), isNotNull);
    expect(await w.brain.cellById('mood:$today'), isNull);
  });

  for (final now in [
    DateTime(2026, 12, 22, 0, 5),
    // Yaz saati geçiş günlerinin ertesi (Berlin/Londra, New York, Kahire).
    DateTime(2026, 3, 30, 0, 5),
    DateTime(2026, 10, 26, 0, 5),
    DateTime(2026, 3, 9, 0, 5),
    DateTime(2026, 11, 2, 0, 5),
    DateTime(2026, 4, 25, 0, 5),
    DateTime(2027, 1, 1, 0, 5),
  ]) {
    testWidgets('${_k(now)} 00:05 "dün" = önceki takvim günü', (tester) async {
      final w = await _pump(tester, now: now);
      await _send(tester, 'dün 500 ml su içtim');
      await _tap(tester, 'Onayla');
      expect(await _days(w), {
        _k(DateTime(now.year, now.month, now.day - 1, 12)),
      });
    });
  }

  group('geri al: dünün kaydı ve izleri silinir', () {
    for (final (text, del) in [
      ('dün 500 ml su içtim', 'son su kaydını sil'),
      ('dün 7 saat uyudum', 'son uyku kaydını sil'),
      ('dün 50 lira harcadım', 'son harcamayı sil'),
      ('dün maaş 30000 TL yattı', 'son geliri sil'),
      ('dün ruh halim 4', 'son ruh hâli kaydını sil'),
    ]) {
      testWidgets(text, (tester) async {
        final w = await _pump(tester);
        await _send(tester, text);
        await _tap(tester, 'Onayla');
        expect(await _days(w), {yesterday});
        await _send(tester, del);
        await _tap(tester, 'Sil');
        expect(await w.empty, isTrue);
      });
    }
  });

  group('çözülemeyen gün sorulur, bugüne yazılmaz', () {
    for (final (lang, text) in [
      ('tr', 'geçen salı 50 lira harcadım'),
      ('tr', 'geçen hafta 500 ml su içtim'),
      ('tr', 'cuma günü 7 saat uyudum'),
      ('tr', '31 Şubat 50 lira harcadım'),
      ('tr', 'yarın 50 lira harcayacağım'),
      ('en', 'spent 50 TL last Tuesday'),
      ('en', 'mood 4 last week'),
      ('hi', 'कल 500 ml पानी पिया'),
    ]) {
      testWidgets('[$lang] $text', (tester) async {
        final w = await _pump(tester, lang: lang);
        final l = await AppLocalizations.delegate.load(Locale(lang));
        await _send(tester, text);
        expect(find.textContaining(l.captureSheetDateNeeded), findsOneWidget);
        await _tap(tester, l.chatApprove);
        expect(await w.empty, isTrue, reason: 'gün seçilmeden yazılmaz');
      });
    }

    testWidgets('gün seçilince o güne yazılır ve geri alınır', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'geçen salı 50 lira harcadım');
      await _tap(tester, 'Tarih seçin');
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await _tap(tester, 'Tamam');
      expect(find.textContaining('15 Ara 2026'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(await _days(w), {'2026-12-15'});
      expect(w.finance.single.amount, 50);
      await _send(tester, 'son harcamayı sil');
      await _tap(tester, 'Sil');
      expect(await w.empty, isTrue);
    });

    testWidgets('miktar sorusundan sonra gelen miktar sessizce bugüne gitmez', (
      tester,
    ) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(await w.empty, isTrue);
    });
  });

  group('yazılı tarih', () {
    for (final (lang, text, day, amount) in [
      ('tr', "3 Kasım'da 450 TL harcadım", '2026-11-03', 450),
      ('tr', "3 Kasım'da, 450 TL harcadım", '2026-11-03', 450),
      ('tr', '12.11.2026 market 85,50 TL', '2026-11-12', 85.5),
      ('tr', "ayın 3'ünde 450 TL harcadım", '2026-12-03', 450),
      ('tr', '3 gün önce 450 TL harcadım', '2026-12-19', 450),
      ('en', 'spent 450 TL on Nov 3', '2026-11-03', 450),
      ('en', 'Nov 3, 2026 spent 450 TL', '2026-11-03', 450),
      ('en', '11/3 groceries 450 TL', '2026-11-03', 450),
    ]) {
      testWidgets('[$lang] $text → $day, $amount', (tester) async {
        final w = await _pump(tester, lang: lang);
        await _send(tester, text);
        await _tap(tester, lang == 'tr' ? 'Onayla' : 'Approve');
        expect(w.finance.single.amount, amount);
        expect(await _days(w), {day});
      });
    }
  });

  testWidgets('iki kayıt kendi gününü korur', (tester) async {
    final w = await _pump(tester);
    await _send(tester, 'dün 50 lira harcadım, bugün 500 ml su içtim');
    await _tap(tester, 'Onayla');
    await _tap(tester, 'Onayla');
    expect(_k(w.finance.single.date), yesterday);
    expect(_k(w.health.single.date), today);
  });

  testWidgets('günsüz ikinci kayıt: gün açık kalır, bugüne yazılmaz', (
    tester,
  ) async {
    final w = await _pump(tester);
    await _send(tester, 'dün 50 lira harcadım ve 500 ml su içtim');
    expect(find.textContaining('tarih gerekli'), findsOneWidget);
    await _tap(tester, 'Onayla');
    await _tap(tester, 'Onayla', last: true);
    expect(w.finance, hasLength(1));
    expect(w.health, isEmpty);
  });

  group('karşı örnek: bugüne yazılır, gün sorulmaz', () {
    for (final (lang, text) in [
      ('tr', 'bugün 50 lira harcadım'),
      ('tr', 'dünya kitabevi 50 lira'),
      ('tr', 'Dündar Market 50 TL'),
      ('tr', 'pazar alışverişi 50 lira'),
      ('tr', '"Dün" kafe 50 lira'),
      ('en', 'spent 50 TL at the Tuesdayz shop'),
    ]) {
      testWidgets('[$lang] $text', (tester) async {
        final w = await _pump(tester, lang: lang);
        await _send(tester, text);
        expect(find.textContaining('tarih gerekli'), findsNothing);
        await _tap(tester, lang == 'tr' ? 'Onayla' : 'Approve');
        expect(await _days(w), {today});
        expect(w.finance.single.amount, 50);
      });
    }
  });

  test(
    'tek partide iki gün: her aday kendi gününe, günsüz olan verilen güne',
    () async {
      final w = CaptureWorld();
      CaptureCandidate water(double ml, DateTime? day) =>
          CaptureCandidate.fromCapturedEntry(
            CapturedEntry(
              type: CaptureType.water,
              raw: 'su $ml',
              amount: ml,
              unit: 'ml',
            ),
            createdAt: _now,
            date: day,
          ).confirm(_now);
      await CaptureCommitService(
        store: w.candidates,
        legacy: QuickCaptureApplyService(w),
      ).commit(
        [water(100, DateTime(2026, 12, 21)), water(200, null)],
        day: _now,
        ownerRef: captureOwner,
      );
      expect(
        {for (final e in w.health) e.value: _k(e.date)},
        {100.0: yesterday, 200.0: today},
      );
    },
  );

  testWidgets('AI kartı bugünden farklı günü gösterir', (tester) async {
    await _pump(tester, ai: _AiParse(yesterday));
    await _send(tester, 'dün 500 ml su içtim');
    expect(find.textContaining('21 Ara 2026'), findsOneWidget);
  });
}
