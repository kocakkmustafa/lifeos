// FK2 — çevrimdışı, kayda dayalı mentör yanıtı.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/mentor_answer.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/mentor_answer_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

final _today = DateTime(2026, 11, 1, 21);

Map<String, double> _days(Map<int, double> agoToValue) => {
  for (final e in agoToValue.entries)
    () {
      final d = DateTime(2026, 11, 1 - e.key);
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
    }(): e.value,
};

final _byKindDay = {
  'sleep': _days({0: 7, 1: 6, 2: 8, 10: 6, 11: 5}),
  'mood': _days({0: 4, 3: 3}),
  'steps': _days({40: 9000}),
};
const _terms = {
  'sleep': ['Uyku'],
  'mood': ['Ruh hâli'],
  'steps': ['Adım'],
};
const _insight = CrossMetricInsight(
  metricA: 'sleep',
  metricB: 'mood',
  r: 0.9,
  n: 12,
  verdict: CorrelationVerdict.strong,
  note: '',
  lagDays: 1,
);

MentorAnswer _ask(String q) => answerFromRecords(
  q,
  byKindDay: _byKindDay,
  termsFor: _terms,
  insights: const [_insight],
  today: _today,
);

void main() {
  cardTests();
  test('soru metrikle eşleşir; son 7 gün ve önceki 30 gün ayrı', () {
    final a = _ask('Uykum nasıl gidiyor?');
    expect(a.understood, isTrue);
    final s = a.metrics.single;
    expect(s.kind, 'sleep');
    expect(s.recentMean, 7);
    expect(s.recentDays, 3);
    expect(s.baselineMean, 5.5);
    expect(s.baselineDays, 2);
    expect(a.insights.single.key, _insight.key);
    expect(a.sourceDays, 5);
  });

  test('Türkçe büyük harf ve şapka farkı yok sayılır', () {
    expect(_ask('RUH HALİM nasıl?').metrics.single.kind, 'mood');
    expect(_ask('ruh hali').metrics.single.kind, 'mood');
  });

  test('pencere dışındaki kayıt kaynağa sayılmaz', () {
    final s = _ask('adım sayım?').metrics.single;
    expect(s.recentMean, isNull);
    expect(s.baselineMean, isNull);
    expect(_ask('adım sayım?').sourceDays, 0);
  });

  test('eşleşme yoksa uydurmaz; kaydı olan alanları sıralar', () {
    final a = _ask('Kariyerim hakkında ne düşünüyorsun?');
    expect(a.understood, isFalse);
    expect(a.metrics, isEmpty);
    expect(a.insights, isEmpty);
    expect(a.available, ['sleep', 'mood', 'steps']);
  });

  test('normalizeMentorText', () {
    expect(normalizeMentorText('İçgörü ŞÜPHE Ğ'), 'icgoru suphe g');
  });
}

// Kart: sayı + içgörü + kaynak; eşleşme yoksa uydurmaz.
Widget _card(MentorAnswer a) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: MentorAnswerCard(answer: a, view: BrainInsightsView.empty),
  ),
);

void cardTests() {
  testWidgets('kart sayıyı, içgörüyü ve kaynağı yazar', (tester) async {
    await tester.pumpWidget(_card(_ask('uykum')));
    expect(find.textContaining('son 7 günde ortalama 7'), findsOneWidget);
    expect(find.textContaining('(3 gün)'), findsOneWidget);
    expect(find.textContaining('Kaynak: 5 günlük'), findsOneWidget);
    expect(find.textContaining('ertesinde'), findsOneWidget);
  });

  testWidgets('eşleşme yoksa kaydı olan alanları söyler', (tester) async {
    await tester.pumpWidget(_card(_ask('kariyerim')));
    expect(find.textContaining('bağlayamadım'), findsOneWidget);
    expect(find.textContaining('Kaynak:'), findsNothing);
  });
}
