// FK1 / K5 — kayda dayalı mentör bildirimi: an, olgu seçimi, metin, tercih.
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// FDR + gecikme kapısından geçmiş sonuç; kapısız ilişkiden olgu türetilmez.
LagTestResult _gated(int n, int lag) => LagTestResult(
  n: n,
  lag: lag,
  status: LagTestStatus.ok,
  rho: 0.7,
  p: 0.001,
  q: 0.001,
  level: InsightConfidence.high,
);

List<MemoryFact> _facts() => deriveInsightFacts(
  [
    CrossMetricInsight(
      metricA: 'sleep',
      metricB: 'mood',
      r: 0.9,
      n: 21,
      verdict: CorrelationVerdict.strong,
      note: '',
      lagDays: 1,
      confidence: _gated(21, 1),
    ),
    CrossMetricInsight(
      metricA: 'steps',
      metricB: 'mood',
      r: -0.7,
      n: 18,
      verdict: CorrelationVerdict.candidate,
      note: '',
      confidence: _gated(18, 0),
    ),
  ],
  domains: const {
    'sleep': LifeDomain.health,
    'steps': LifeDomain.health,
    'mood': LifeDomain.life,
  },
  enabledSensitive: const {'health', 'finance', 'relationships'},
  now: DateTime(2026, 11, 1),
);

void main() {
  singleDailyNoticeTests();
  group('mentorNoticeFireTime', () {
    test('günlük: bugün 20:30 geçmediyse bugün, geçtiyse yarın', () {
      expect(
        mentorNoticeFireTime(
          now: DateTime(2026, 11, 1, 9),
          frequency: MentorNoticeFrequency.daily,
        ),
        DateTime(2026, 11, 1, 20, 30),
      );
      expect(
        mentorNoticeFireTime(
          now: DateTime(2026, 11, 1, 20, 30),
          frequency: MentorNoticeFrequency.daily,
        ),
        DateTime(2026, 11, 2, 20, 30),
      );
    });

    test('haftalık: sonraki Cumartesi 20:30; kapalı: null', () {
      // 2026-11-01 Pazar.
      expect(
        mentorNoticeFireTime(
          now: DateTime(2026, 11, 1, 9),
          frequency: MentorNoticeFrequency.weekly,
        ),
        DateTime(2026, 11, 7, 20, 30),
      );
      expect(
        mentorNoticeFireTime(
          now: DateTime(2026, 11, 7, 21),
          frequency: MentorNoticeFrequency.weekly,
        ),
        DateTime(2026, 11, 14, 20, 30),
      );
      expect(
        mentorNoticeFireTime(
          now: DateTime(2026, 11, 1),
          frequency: MentorNoticeFrequency.off,
        ),
        isNull,
      );
    });
  });

  group('pickMentorNoticeFact', () {
    const all = {'health', 'finance', 'relationships'};

    test('yalnız türetilmiş olgular; kayıt yoksa bildirim yok', () {
      final user = const MemoryFact(
        id: 'u1',
        content: 'Prefers morning runs.',
        addedAt: '2026-11-01T00:00:00.000',
      );
      expect(
        pickMentorNoticeFact(
          [user],
          fireAt: DateTime(2026, 11, 1),
          enabledSensitive: all,
        ),
        isNull,
      );
      expect(
        pickMentorNoticeFact(
          const [],
          fireAt: DateTime(2026, 11, 1),
          enabledSensitive: all,
        ),
        isNull,
      );
    });

    test('kapalı kategori ve silinmiş olgu seçilmez', () {
      final facts = _facts();
      expect(
        pickMentorNoticeFact(
          facts,
          fireAt: DateTime(2026, 11, 1),
          enabledSensitive: const {'finance'},
        ),
        isNull,
      );
      final deleted = [for (final f in facts) f.copyWith(deleted: true)];
      expect(
        pickMentorNoticeFact(
          deleted,
          fireAt: DateTime(2026, 11, 1),
          enabledSensitive: all,
        ),
        isNull,
      );
    });

    test('L2-099: an offer not kept and a relation the numbers no longer '
        'carry are never in the notice', () {
      final facts = _facts();
      for (final f in [
        for (final f in facts) f.copyWith(pending: true),
        for (final f in facts) f.copyWith(unsupported: true),
      ]) {
        expect(
          pickMentorNoticeFact(
            [f],
            fireAt: DateTime(2026, 11, 1),
            enabledSensitive: all,
          ),
          isNull,
        );
      }
      expect(
        pickMentorNoticeFact(
          facts,
          fireAt: DateTime(2026, 11, 1),
          enabledSensitive: all,
        ),
        isNotNull,
      );
    });

    test('gün gün döner; aynı gün aynı olgu', () {
      final facts = _facts();
      final d1 = pickMentorNoticeFact(
        facts,
        fireAt: DateTime(2026, 11, 1, 20, 30),
        enabledSensitive: all,
      );
      final d2 = pickMentorNoticeFact(
        facts,
        fireAt: DateTime(2026, 11, 2, 20, 30),
        enabledSensitive: all,
      );
      final again = pickMentorNoticeFact(
        facts.reversed.toList(),
        fireAt: DateTime(2026, 11, 1, 8),
        enabledSensitive: all,
      );
      expect(d1, isNotNull);
      expect(d2!.id, isNot(d1!.id));
      expect(again!.id, d1.id);
    });
  });

  test('kaynak gün sayısı kanonik içerikten okunur', () {
    final f = _facts().first;
    expect(mentorNoticeSampleSize(f), 21);
    expect(
      mentorNoticeSampleSize(
        const MemoryFact(id: 'x', content: 'no source', addedAt: ''),
      ),
      isNull,
    );
  });

  test('bildirim metni sabittir: cümleyi ve gün sayısını taşımaz, nerede '
      'okunacağını kullanıcının dilinde söyler', () {
    final f = _facts().first;
    for (final locale in AppLocale.supported) {
      final l10n = lookupAppLocalizations(locale);
      final sentence = insightSentenceFor(
        l10n,
        a: f.sourceRefs[0],
        b: f.sourceRefs[1],
        lagDays: f.lagDays!,
        positive: f.positive!,
      );
      final body = l10n.mentorNoticeBody;
      expect(body, isNot(contains(sentence)));
      expect(body, isNot(matches(RegExp(r'\d'))));
      expect(body, contains(l10n.lifeStringsInsights));
    }
    expect(
      lookupAppLocalizations(const Locale('tr')).mentorNoticeBody,
      isNot(lookupAppLocalizations(const Locale('en')).mentorNoticeBody),
    );
  });

  test('tercih: varsayılan günlük, değişiklik kalıcı', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(
      await c.read(mentorNoticePreferencesProvider.future),
      MentorNoticeFrequency.daily,
    );
    await c
        .read(mentorNoticePreferencesProvider.notifier)
        .set(MentorNoticeFrequency.weekly);
    final prefs = await SharedPreferences.getInstance();
    expect(MentorNoticePreferences.read(prefs), MentorNoticeFrequency.weekly);
  });
}

// Onboarding vaadi "günde en fazla 1 bildirim": rutin hatırlatması varsa
// mentör notu ayrı bildirim olmaz, taşıyıcı hatırlatmaya eklenir.
void singleDailyNoticeTests() {
  group('tek bildirim', () {
    test('hatırlatma yoksa taşıyıcı yok: not tek başına gider', () {
      expect(mentorNoticeCarrier(const {}), isNull);
    });

    test('taşıyıcı mentör saatine (20:30) en yakın hatırlatmadır', () {
      expect(
        mentorNoticeCarrier(const {
          'sabah': 7 * 60,
          'aksam': 22 * 60 + 30,
          'ogle': 13 * 60,
        }),
        'aksam',
      );
    });

    test('eşit uzaklıkta kimlik sırası: her açılışta aynı taşıyıcı', () {
      expect(mentorNoticeCarrier(const {'b': 20 * 60, 'a': 21 * 60}), 'a');
    });

    test('yalnız günlük not tekrarlanan hatırlatmaya gömülür', () {
      expect(
        mentorNoticeMergesIntoRoutine(MentorNoticeFrequency.daily),
        isTrue,
      );
      expect(
        mentorNoticeMergesIntoRoutine(MentorNoticeFrequency.weekly),
        isFalse,
      );
      expect(mentorNoticeMergesIntoRoutine(MentorNoticeFrequency.off), isFalse);
    });

    test('servis: günlükte ayrı not kurulmaz; haftalıkta not kendi gününe', () {
      final src = File(
        'lib/core/services/routine_notification_service.dart',
      ).readAsStringSync();
      final rearm = src.substring(
        src.indexOf('Future<void> rearmMentorNotice() async {\n    try'),
      );
      final carrierBranch = rearm.substring(
        rearm.indexOf('if (carrier != null)'),
        rearm.indexOf('if (fireAt == null || body == null)'),
      );
      expect(carrierBranch, contains('mentorNoticeMergesIntoRoutine'));
      expect(carrierBranch, contains('mentorNote: merge ? body : null'));
      final mergeBlock = carrierBranch.substring(
        carrierBranch.indexOf('if (merge)'),
      );
      expect(mergeBlock, contains('_dropOneOff(_mentorNoticeNotifId)'));
      expect(mergeBlock, contains('return;'));
      expect(carrierBranch, isNot(contains('_armOneOff')));
      // Haftalıkta akış tek seferlik kuruluma düşer.
      final tail = rearm.substring(
        rearm.indexOf('if (fireAt == null || body == null)'),
      );
      expect(tail, contains('_armOneOff'));
    });
  });
}
