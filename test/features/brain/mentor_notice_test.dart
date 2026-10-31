// FK1 / K5 — kayda dayalı mentör bildirimi: an, olgu seçimi, metin, tercih.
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
