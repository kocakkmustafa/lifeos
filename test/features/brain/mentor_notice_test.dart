// FK1 / K5 — kayda dayalı mentör bildirimi: an, olgu seçimi, metin, tercih.
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';

List<MemoryFact> _facts() => deriveInsightFacts(
  [
    const CrossMetricInsight(
      metricA: 'sleep',
      metricB: 'mood',
      r: 0.9,
      n: 12,
      verdict: CorrelationVerdict.strong,
      note: '',
      lagDays: 1,
    ),
    const CrossMetricInsight(
      metricA: 'steps',
      metricB: 'mood',
      r: -0.7,
      n: 9,
      verdict: CorrelationVerdict.candidate,
      note: '',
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
    expect(mentorNoticeSampleSize(f), 12);
    expect(
      mentorNoticeSampleSize(
        const MemoryFact(id: 'x', content: 'no source', addedAt: ''),
      ),
      isNull,
    );
  });

  test('bildirim metni kullanıcının dilinde ve kaynağı yazar', () {
    final f = _facts().first;
    String body(String lang) {
      final l10n = lookupAppLocalizations(Locale(lang));
      return l10n.mentorNoticeBody(
        insightSentenceFor(
          l10n,
          a: f.sourceRefs[0],
          b: f.sourceRefs[1],
          lagDays: f.lagDays!,
          positive: f.positive!,
        ),
        mentorNoticeSampleSize(f)!,
      );
    }

    expect(body('en'), contains('12 days'));
    expect(body('en'), isNot(contains('sleep__mood')));
    expect(body('tr'), contains('12 günlük'));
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

    test('günlükte not her gün biner; haftalıkta yalnız 24 saat içinde', () {
      final now = DateTime(2026, 11, 2, 9); // Pazartesi
      expect(
        mentorNoticeRidesToday(
          now: now,
          fireAt: DateTime(2026, 11, 2, 20, 30),
          frequency: MentorNoticeFrequency.daily,
        ),
        isTrue,
      );
      expect(
        mentorNoticeRidesToday(
          now: now,
          fireAt: DateTime(2026, 11, 7, 20, 30),
          frequency: MentorNoticeFrequency.weekly,
        ),
        isFalse,
      );
      expect(
        mentorNoticeRidesToday(
          now: DateTime(2026, 11, 7, 9),
          fireAt: DateTime(2026, 11, 7, 20, 30),
          frequency: MentorNoticeFrequency.weekly,
        ),
        isTrue,
      );
      expect(
        mentorNoticeRidesToday(
          now: now,
          fireAt: null,
          frequency: MentorNoticeFrequency.off,
        ),
        isFalse,
      );
    });

    test('servis: taşıyıcı varken ayrı mentör bildirimi kurulmaz', () {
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
      expect(carrierBranch, contains('cancel(_mentorNoticeNotifId)'));
      expect(carrierBranch, contains('mentorNote:'));
      expect(carrierBranch, contains('return;'));
      expect(carrierBranch, isNot(contains('_armOneOff')));
    });
  });
}
