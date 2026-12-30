// L2-036-R1 — sohbet kaydı söylenen güne yazılır: "dün" bugüne yazılmaz, onay
// kartı günü gösterir, çözülemeyen gün sessizce bugün sayılmaz (kullanıcı seçer).
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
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
  _AiParse(this.date, [this.more = const [], this.ml = const []]);
  final String date;
  final List<String> more;

  /// Millilitres per row; 500 where none is given.
  final List<num> ml;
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
      for (final (i, d) in [date, ...more].indexed)
        AiAction(
          type: 'health_log',
          date: d,
          data: {'type': 'health_log', 'water_ml': i < ml.length ? ml[i] : 500},
        ),
    ],
  );
}

/// AI yazımının gününü kaydeder.
class _AiApply implements AiEntryApplyService {
  final dates = <String>[];
  AiAnswerSource? source;

  /// What the real bridge's own check would write (L2-061).
  final savable = <bool>[];
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    this.source = source;
    final v = source.check(result);
    savable.addAll([for (final (i, _) in result.actions.indexed) v.canSave(i)]);
    dates.addAll([for (final a in result.actions) a.date]);
    return result.actions.length;
  }
}

Object? _notes;

Future<CaptureWorld> _pump(
  WidgetTester tester, {
  DateTime? now,
  String lang = 'tr',
  String code = 'TRY',
  AiParseService? ai,
  _AiApply? aiApply,
}) async {
  final world = CaptureWorld();
  _notes = null;
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(now ?? _now)),
      aiAvailableProvider.overrideWith((ref) async => ai != null),
      if (ai != null) aiParseServiceProvider.overrideWithValue(ai),
      if (aiApply != null)
        aiEntryApplyServiceProvider.overrideWithValue(aiApply),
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
        ChatPendingStore(
          read: (_) => _notes,
          write: (_, v) async => _notes = v,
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

  // Geçmiş zamanla söylenen hafta günü son geçen o gündür; kart günü
  // kaydetmeden ÖNCE gösterir, onaysız yazım yoktur.
  for (final (lang, text, shown, day) in [
    ('tr', 'geçen salı 50 lira harcadım', '15 Ara 2026', '2026-12-15'),
    ('tr', 'cuma günü 7 saat uyudum', '18 Ara 2026', '2026-12-18'),
    ('tr', 'pazartesi 500 ml su içtim', '21 Ara 2026', yesterday),
    ('en', 'spent 50 TL last Tuesday', 'Dec 15, 2026', '2026-12-15'),
    ('en', 'drank 500 ml water on Sunday', 'Dec 20, 2026', '2026-12-20'),
  ]) {
    testWidgets('[$lang] "$text" → kart $shown gösterir, sonra yazılır', (
      tester,
    ) async {
      final w = await _pump(tester, lang: lang);
      await _send(tester, text);
      expect(find.textContaining(shown), findsOneWidget);
      expect(await w.empty, isTrue, reason: 'onaysız yazım yok');
      await _tap(tester, lang == 'tr' ? 'Onayla' : 'Approve');
      expect(await _days(w), {day});
      final saved = (await w.candidates.confirmedFor(captureOwner)).single;
      expect(saved.dateKey, day);
    });
  }

  testWidgets('geçen salı ödenen fatura o günün, öbür tutar gün ister', (
    tester,
  ) async {
    final w = await _pump(tester);
    await _send(tester, 'geçen salı 300 TL fatura ödedim, 50 lira harcadım');
    expect(find.textContaining('15 Ara 2026'), findsOneWidget);
    expect(find.textContaining('tarih gerekli'), findsOneWidget);
    expect(await w.empty, isTrue);
    await _tap(tester, 'Onayla');
    expect(await _days(w), {'2026-12-15'});
    expect(w.finance.single.amount, 300, reason: '50 lira gün bekler');
  });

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
      ('tr', 'birkaç gün önce 50 lira harcadım'),
      ('tr', 'geçen hafta 500 ml su içtim'),
      ('tr', 'birkaç gün önce 7 saat uyudum'),
      ('tr', 'salı günü 50 lira'),
      ('tr', '31 Şubat 50 lira harcadım'),
      ('en', 'spent 50 TL a few days ago'),
      ('en', 'spent 50 TL on Tuesday'),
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

    // L2-053: gelecekteki harcama bir plandır; yönlendiricide durur, ne kart
    // ne bekleyen not olur (eskiden gün sorulan kart çıkıyordu).
    testWidgets('[tr] yarın 50 lira harcayacağım: plan, kart yok', (
      tester,
    ) async {
      final w = await _pump(tester);
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await _send(tester, 'yarın 50 lira harcayacağım');
      expect(find.text(l.routePlanNotSaved), findsOneWidget);
      expect(find.text(l.chatApprove), findsNothing);
      expect(await w.empty, isTrue);
    });

    testWidgets('gün seçilince o güne yazılır ve geri alınır', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'geçen hafta 50 lira harcadım');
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

  // İkinci inceleme (2026-12-22): kayıt yolu.
  testWidgets('ödenen fatura söylenen günün gideridir, öbür tutar gün ister', (
    tester,
  ) async {
    final w = await _pump(tester);
    await _send(tester, 'dün 300 TL fatura ödedim ve 50 lira harcadım');
    expect(find.textContaining('tarih gerekli'), findsOneWidget);
    await _tap(tester, 'Onayla');
    expect(await _days(w), {yesterday}, reason: 'bugüne yazılmaz');
    expect(w.finance.single.amount, 300, reason: '50 lira gün bekler');
  });

  testWidgets('ödenen faturanın açık günü saklanmaz, iki tutar da sorulur', (
    tester,
  ) async {
    final w = await _pump(tester);
    await _send(tester, 'geçen hafta 300 TL fatura ödedim, 50 lira harcadım');
    expect(find.textContaining('tarih gerekli'), findsNWidgets(2));
    await _tap(tester, 'Onayla');
    expect(await w.empty, isTrue);
  });

  testWidgets('fatura vadesi kaydın günü değildir', (tester) async {
    final w = await _pump(tester);
    await _send(tester, 'cuma günü 300 TL fatura var, 50 lira harcadım');
    await _tap(tester, 'Onayla');
    expect(await _days(w), {today});
  });

  group('gün sorusu yanıtlanana kadar açık kalır', () {
    testWidgets('Düzelt ve yeniden gönder', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '500 ml su içtim');
      await _tap(tester, 'Düzelt');
      await tester.tap(find.byKey(const ValueKey('chat-send')));
      await tester.pumpAndSettle();
      expect(find.textContaining('tarih gerekli'), findsNWidgets(2));
      await _tap(tester, 'Onayla', last: true);
      expect(await w.empty, isTrue);
    });

    testWidgets('araya giren kısa yanıt', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '500 ml');
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(await w.empty, isTrue);
    });

    testWidgets('gün seçilince kapanır; yeni kayıt bugüne yazılır', (
      tester,
    ) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '500 ml su içtim');
      await _tap(tester, 'Tarih seçin');
      await tester.tap(find.text('21'));
      await _tap(tester, 'Tamam');
      await _tap(tester, 'Onayla');
      expect(await _days(w), {yesterday});
      await _send(tester, '200 ml su içtim');
      await _tap(tester, 'Onayla');
      expect(_k(w.health.last.date), today);
    });

    testWidgets('açıkça başka kayıt: sorulmaz', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '50 lira harcadım');
      await _tap(tester, 'Onayla');
      expect(await _days(w), {today});
    });
  });

  group('açık gün yalnız kendi türü yanıtlanınca kapanır', () {
    testWidgets('öbür türün günü seçildi', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'geçen hafta 50 lira harcadım ve biraz su içtim');
      await _tap(tester, 'Tarih seçin');
      await tester.tap(find.text('15'));
      await _tap(tester, 'Tamam');
      await _tap(tester, 'Onayla');
      expect(await _days(w), {'2026-12-15'});
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(w.health, isEmpty);
    });

    testWidgets('araya başka türden kayıt girdi', (tester) async {
      final w = await _pump(tester);
      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '50 lira harcadım');
      await _tap(tester, 'Onayla');
      expect(_k(w.finance.single.date), today);
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(w.health, isEmpty);
    });

    testWidgets('Düzelt, sohbetten çık, dön: soru taslakla gelir', (
      tester,
    ) async {
      final w = await _pump(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ChatPage)),
      );
      Future<void> show(Widget home) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildAppTheme(brightness: Brightness.light),
              locale: const Locale('tr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: home,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await _send(tester, 'dün biraz su içtim');
      await _send(tester, '500 ml su içtim');
      await _tap(tester, 'Düzelt');
      await show(const SizedBox());
      await show(const ChatPage());
      expect(find.text('500 ml su içtim'), findsOneWidget, reason: 'taslak');
      await tester.tap(find.byKey(const ValueKey('chat-send')));
      await tester.pumpAndSettle();
      expect(find.textContaining('tarih gerekli'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(await w.empty, isTrue);
    });
  });

  testWidgets('bugünün kartı da gününü gösterir', (tester) async {
    await _pump(tester);
    await _send(tester, '50 lira harcadım');
    expect(find.textContaining('22 Ara 2026'), findsOneWidget);
  });

  testWidgets('kalan not önceki sorunun gününü almaz', (tester) async {
    await _pump(tester);
    await _send(tester, 'dün biraz su içtim');
    await _send(tester, '500 ml su içtim ve kahve 45');
    expect('$_notes', contains('kahve 45'));
    expect('$_notes', isNot(contains('dün')));
  });

  testWidgets('kalan not gününü taşır', (tester) async {
    await _pump(tester);
    await _send(tester, 'dün 50 lira harcadım ve kahve 45');
    expect('$_notes', contains('dün kahve 45'));
  });

  group('AI kartı', () {
    // L2-061: metinde olmayan miktar (400 yazıldı, model 500 dedi) kartta
    // tek başına sorulur; onaylanmadan kart onaylanamaz.
    testWidgets('metinde kaynağı olmayan miktar sorulur, onayla açılır', (
      tester,
    ) async {
      final apply = _AiApply();
      await _pump(tester, ai: _AiParse(today), aiApply: apply);
      final l = await AppLocalizations.delegate.load(const Locale('tr'));
      await _send(tester, '400 ml su içtim');
      expect(
        find.textContaining(l.aiSourceNotInText(l.aiSourceFieldAmount)),
        findsOneWidget,
      );
      await _tap(tester, l.chatApprove);
      expect(apply.dates, isEmpty, reason: 'kaynaksız miktar yazılmaz');
      await _tap(tester, l.aiSourceConfirm(l.aiSourceFieldAmount, '500'));
      await _tap(tester, l.chatApprove);
      expect(apply.dates, [today]);
      expect(apply.source!.confirmed, {(0, SourceField.amount, 'water_ml')});
      expect(apply.source!.text, '400 ml su içtim');
    });

    // L2-061 r2 point 11: a day picked for one row can leave another row's
    // day without a source; that row is asked too.
    testWidgets('seçilen gün başka satırın gününü açarsa o da sorulur', (
      tester,
    ) async {
      final apply = _AiApply();
      await _pump(
        tester,
        ai: _AiParse('2026-12-01', [yesterday]),
        aiApply: apply,
      );
      await _send(tester, 'dün 500 ml su, bugün 500 ml su içtim');
      expect(find.textContaining('Tarih seçin'), findsOneWidget);
      await tester.tap(find.textContaining('Tarih seçin'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('21'));
      await _tap(tester, 'Tamam');
      // Both rows on yesterday, today has none: the other row is asked now.
      expect(find.textContaining('Tarih seçin'), findsNWidgets(2));
      await _tap(tester, 'Onayla');
      expect(apply.dates, isEmpty, reason: 'öbür satırın günü açık');
      final pills = find.textContaining('Tarih seçin');
      await tester.ensureVisible(pills.at(1));
      await tester.pumpAndSettle();
      await tester.tap(pills.at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('22'));
      await _tap(tester, 'Tamam');
      await _tap(tester, 'Onayla');
      expect(apply.dates, [yesterday, today]);
      expect(apply.savable, [true, true]);
    });

    // L2-061 r2 point 12: the card and the write check read the same clock;
    // an empty model date is the card's day, not the wall clock's.
    testWidgets('boş model günü kartın saatiyle denetlenir', (tester) async {
      final apply = _AiApply();
      await _pump(tester, ai: _AiParse(''), aiApply: apply);
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('tarih gerekli'), findsNothing);
      await _tap(tester, 'Onayla');
      expect(apply.dates, ['']);
      expect(apply.savable, [true], reason: 'kartın onayladığı yazılır');
    });

    testWidgets('sorulan günde kart yalnız kendi saatinin gününü anar', (
      tester,
    ) async {
      final apply = _AiApply();
      // The card's clock is never the wall clock's day while the test runs.
      final at = DateTime(2025, 3, 14, 23, 58);
      await _pump(tester, now: at, ai: _AiParse(''), aiApply: apply);
      await _send(tester, 'dün 500 ml su içtim');
      expect(find.textContaining('Tarih seçin'), findsOneWidget);
      final wall = DateFormat.yMMMEd('tr').format(DateTime.now());
      expect(find.textContaining(wall), findsNothing);
    });

    testWidgets('günü her zaman gösterir, bugünü de', (tester) async {
      final apply = _AiApply();
      await _pump(tester, ai: _AiParse(today), aiApply: apply);
      await _send(tester, '500 ml su içtim');
      expect(find.textContaining('22 Ara 2026'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(apply.dates, [today]);
    });

    testWidgets('seçilen gün yalnız kendi satırına yazılır, düzeltilebilir', (
      tester,
    ) async {
      final apply = _AiApply();
      await _pump(
        tester,
        // One written amount is one record (L2-061): each row its own.
        ai: _AiParse(yesterday, [today, today], [500, 300, 200]),
        aiApply: apply,
      );
      await _send(
        tester,
        'dün 500 ml su, geçen salı 300 ml su, geçen cuma 200 ml su içtim',
      );
      final pills = find.textContaining('Tarih seçin');
      expect(pills, findsNWidgets(2));
      Future<void> pick(int pill, String day) async {
        await tester.ensureVisible(pills.at(pill));
        await tester.pumpAndSettle();
        await tester.tap(pills.at(pill));
        await tester.pumpAndSettle();
        await tester.tap(find.text(day));
        await _tap(tester, 'Tamam');
      }

      await pick(0, '15');
      await _tap(tester, 'Onayla');
      expect(apply.dates, isEmpty, reason: 'ikinci gün daha seçilmedi');
      await pick(1, '18');
      await pick(0, '14');
      await _tap(tester, 'Onayla');
      expect(apply.dates, [yesterday, '2026-12-14', '2026-12-18']);
    });

    for (final text in [
      'bugün 500 ml su, geçen hafta 500 ml su içtim',
      'bugün 500 ml su, geçen salı 500 ml su içtim',
      'bugün 500 ml su, dün 500 ml su içtim',
    ]) {
      testWidgets('model iki satırı da bugüne koydu: sorulur ($text)', (
        tester,
      ) async {
        final apply = _AiApply();
        await _pump(tester, ai: _AiParse(today, [today]), aiApply: apply);
        await _send(tester, text);
        expect(find.textContaining('Tarih seçin'), findsNWidgets(2));
        await _tap(tester, 'Onayla');
        expect(apply.dates, isEmpty);
      });
    }

    testWidgets('model geçmiş hafta gününü doldurdu: kart günü gösterir', (
      tester,
    ) async {
      final apply = _AiApply();
      await _pump(tester, ai: _AiParse('2026-12-15'), aiApply: apply);
      await _send(tester, 'geçen salı 500 ml su içtim');
      expect(find.textContaining('15 Ara 2026'), findsOneWidget);
      expect(apply.dates, isEmpty, reason: 'onaysız yazım yok');
      await _tap(tester, 'Onayla');
      expect(apply.dates, ['2026-12-15']);
    });

    testWidgets('metinle aynı gün: onaylanır', (tester) async {
      final apply = _AiApply();
      await _pump(tester, ai: _AiParse(yesterday), aiApply: apply);
      await _send(tester, 'dün 500 ml su içtim');
      expect(find.textContaining('21 Ara 2026'), findsOneWidget);
      await _tap(tester, 'Onayla');
      expect(apply.dates, [yesterday]);
    });

    for (final text in ['dün 500 ml su içtim', 'geçen salı 500 ml su içtim']) {
      testWidgets('model bugün dedi, metin demedi: sorulur ($text)', (
        tester,
      ) async {
        final apply = _AiApply();
        await _pump(tester, ai: _AiParse(today), aiApply: apply);
        await _send(tester, text);
        expect(find.textContaining('tarih gerekli'), findsOneWidget);
        await _tap(tester, 'Onayla');
        expect(apply.dates, isEmpty, reason: 'gün seçilmeden yazılmaz');
        await _tap(tester, 'Tarih seçin');
        await tester.tap(find.text('15'));
        await _tap(tester, 'Tamam');
        expect(find.textContaining('15 Ara 2026'), findsOneWidget);
        await _tap(tester, 'Onayla');
        expect(apply.dates, ['2026-12-15']);
      });
    }
  });

  // Yaz saati olmayan bir dilimde (İstanbul, UTC) "eksi 24 saat" da aynı sonucu
  // verir; bu yüzden gün hesabının kaynağı da denetlenir. Geçiş günleri ayrıca
  // TZ=Europe/Berlin ile koşulur.
  test('gün hesabı takvimledir: "eksi 24 saat" yok', () {
    for (final f in [
      'lib/domain/compute/quick_capture_parser.dart',
      'lib/features/chat/local_chat_intent.dart',
      'lib/features/chat/chat_page.dart',
      'lib/features/chat/chat_page_view.dart',
      'lib/features/chat/chat_page_local_life.dart',
      'lib/features/today/domain/capture_commit_service.dart',
      'lib/features/today/domain/quick_capture_apply_service.dart',
    ]) {
      expect(
        File(f).readAsStringSync(),
        isNot(
          matches(
            RegExp(
              r'\.(?:subtract|add)\(\s*(?:const\s+)?Duration\((?:days|hours)',
            ),
          ),
        ),
        reason: f,
      );
    }
    expect(
      captureDaysBefore(DateTime(2026, 3, 30, 0, 5), 1),
      DateTime(2026, 3, 29),
    );
    expect(captureDaysBefore(DateTime(2026, 3, 1), 1), DateTime(2026, 2, 28));
    expect(captureDaysBefore(DateTime(2027, 1, 1), 1), DateTime(2026, 12, 31));
  });
}
