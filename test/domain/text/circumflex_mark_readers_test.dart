// A letter followed by the separate mark U+0302 is read like the joined
// letter by the readers of typed words; places still point into the text.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/core/safety/safety_text.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/routing/route_language.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/domain/routine_metric_mapper.dart';
import 'package:lifeos/features/chat/local_chat_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart';

final now = DateTime(2026, 12, 23, 10);

/// [s] with every circumflex letter typed as letter and separate mark.
String apart(String s) => s
    .replaceAll('â', 'a\u0302')
    .replaceAll('Â', 'A\u0302')
    .replaceAll('î', 'i\u0302')
    .replaceAll('û', 'u\u0302');

void main() {
  test('the chat reader asks for the mood both ways', () {
    for (final s in ['Ruh hâlim kötü', apart('Ruh hâlim kötü')]) {
      final r = parseLocalChat(s, now: now, languageCode: 'tr');
      expect(r.needAmount, [CandidateKind.mood], reason: s);
    }
  });

  test('lab values are read both ways, cut from the text as typed', () {
    const markers = {
      'iron': LabMarkerInfo('iron', 'Demir', 'µg/dL'),
      'plt': LabMarkerInfo('plt', 'Trombosit', '10^3/µL'),
    };
    for (final (said, marker) in [
      ('demîr 80', 'iron'),
      ('trombosît 250', 'plt'),
    ]) {
      final typed = apart(said);
      final r = parseLocalHealth('Bugün: $typed Kâr', markers: markers);
      expect(r.labs.single.markerId, marker);
      expect(r.labs.single.part, typed);
      expect(r.rest, 'Bugün Kâr');
    }
  });

  test('a mood said beside a sport is no workout, both ways', () {
    for (final s in [
      '30 dakika spor ruh hâli',
      'koştum 30 dakika ruh hâli 4',
    ]) {
      for (final t in [s, apart(s)]) {
        final items = proposeStory(
          StoryInput(
            inputId: 'in1',
            text: t,
            ownerRef: 'acct:a',
            writtenAt: now,
            appLanguage: 'tr',
          ),
          [WorkoutKind()],
          now: now,
        );
        expect(items, isEmpty, reason: t);
      }
    }
  });

  test('the text forms are the same both ways', () {
    for (final s in ['ruh hâli', 'Hâlâ', 'rûh', 'Kâğıt', 'mîde']) {
      expect(routeFold(apart(s)), routeFold(s), reason: s);
      expect(
        MemoryQuestionParser.normalize(apart(s)),
        MemoryQuestionParser.normalize(s),
        reason: s,
      );
      expect(normalizeSafetyText(apart(s)), normalizeSafetyText(s), reason: s);
    }
    for (final s in ['Ruh hâli', 'Ruh hâli takibi', 'Sû iç', 'Âlem']) {
      expect(
        routineMetricKind(apart(s), const {}),
        routineMetricKind(s, const {}),
        reason: s,
      );
    }
  });

  test('a message is routed the same both ways, parts as typed', () {
    for (final s in [
      'ruh hâlim iyi değil',
      'bugün ruh hâlim çok kötü hiçbir şey istemiyorum',
      // The joint stands behind the marked word: its place is in [typed].
      'kâğıt aldım 50 lira ve yarın toplantı var',
    ]) {
      final joined = routeMessage(s, appLanguage: 'tr');
      final typed = apart(s);
      final marked = routeMessage(typed, appLanguage: 'tr');
      expect(marked.language, joined.language);
      expect(
        [for (final p in marked.parts) (p.text, p.route)],
        [for (final p in joined.parts) (apart(p.text), p.route)],
      );
    }
  });

  test('a mark on an e or o takes nothing away, the last letter too', () {
    const markers = {'glucose': LabMarkerInfo('glucose', 'Glucose', 'mg/dL')};
    final r = parseLocalHealth('glucose\u0302 95', markers: markers);
    expect(r.labs.single.markerId, 'glucose');
    expect(r.labs.single.part, 'glucose\u0302 95');
    expect(
      MemoryQuestionParser.normalize('coffee\u0302 to\u0302day'),
      'coffee today',
    );
    expect(routineMetricKind('Coffee\u0302', const {}), 'caffeine');
    final items = proposeStory(
      StoryInput(
        inputId: 'in1',
        text: '30 minutes gym coffee\u0302',
        ownerRef: 'acct:a',
        writtenAt: now,
        appLanguage: 'en',
      ),
      [WorkoutKind()],
      now: now,
    );
    expect(items, isEmpty);
  });
}
