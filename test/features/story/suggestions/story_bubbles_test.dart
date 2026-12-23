// L2-066: ilk anlatı ve öneri balonları. Boş sayfa yok (ilk anlatı her
// dilde iki alanlı bir örnek), örnek gerçek kayıt olmaz (köken `example`,
// şerit seçtirmez), kapanan balon tekrar gelmez.
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/suggestions/story_bubbles.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final now = DateTime(2026, 11, 9, 10);
  final en = lookupAppLocalizations(const Locale('en'));

  group('ilk anlatı her dilde iki alan gösterir (boş sayfa yok)', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final tag = locale.toLanguageTag();
      test(tag, () {
        final t = lookupAppLocalizations(locale);
        final text = firstStoryText(t);
        final r = parseCaptureCandidates(
          text,
          now: now,
          dayFirst: locale.languageCode != 'en',
        );
        expect(
          r.any((c) => c.kind == CandidateKind.expense && c.amount == 120),
          isTrue,
          reason: '$tag "$text"',
        );
        expect(
          r.any((c) => c.kind == CandidateKind.sleep && c.amount == 7),
          isTrue,
          reason: '$tag "$text"',
        );
        // Yönlendirici onu kayıt sayar: soru ya da olumsuzluk değil.
        final routed = routeMessage(text, appLanguage: locale.languageCode);
        expect(routed.parts, isNotEmpty, reason: text);
        expect(
          routed.parts.every(
            (p) =>
                p.route != MessageRoute.question &&
                p.route != MessageRoute.negation,
          ),
          isTrue,
          reason: '$tag "$text"',
        );
        // İlk balon her dilde ilk anlatıdır.
        final first = storyBubbles(t).first;
        expect(first.id, firstStoryBubbleId);
        expect(first.act, BubbleAct.example);
      });
    }
  });

  test('balon kimlikleri tekil ve dilden bağımsız', () {
    final ids = [for (final b in storyBubbles(en)) b.id];
    expect(ids.toSet().length, ids.length);
    for (final locale in AppLocalizations.supportedLocales) {
      expect([
        for (final b in storyBubbles(lookupAppLocalizations(locale))) b.id,
      ], ids);
    }
  });

  group('visibleBubbles', () {
    final all = storyBubbles(en);

    test('kapanan hiç gelmez, ilk anlatı açıkken ilk sırada', () {
      final open = visibleBubbles(all, {});
      expect(open.first.id, firstStoryBubbleId);
      expect(open, hasLength(3));
      final afterClose = visibleBubbles(all, {firstStoryBubbleId});
      expect(afterClose.map((b) => b.id), isNot(contains(firstStoryBubbleId)));
      expect(afterClose, hasLength(3));
    });

    test('aynı kimlik iki kez gösterilmez', () {
      final twice = [...all, ...all];
      final shown = visibleBubbles(twice, {}, max: 99);
      expect(shown.map((b) => b.id).toSet().length, shown.length);
      expect(shown, hasLength(all.length));
    });

    test('hepsi kapanınca hiç balon yok', () {
      expect(visibleBubbles(all, {for (final b in all) b.id}), isEmpty);
    });
  });

  group('örnek anlatı kayıt olmaz', () {
    final first = storyBubbles(en).first;

    test('köken example, metin balonun metni, her gösterim ayrı kimlik', () {
      final a = exampleInput(first, ownerRef: 'guest', now: now);
      final b = exampleInput(
        first,
        ownerRef: 'guest',
        now: now.add(const Duration(seconds: 1)),
      );
      expect(a.origin, StoryOrigin.example);
      expect(a.text, firstStoryText(en));
      expect(a.ownerRef, 'guest');
      expect(a.inputId, isNot(b.inputId));
      expect(a.inputId, startsWith('example:$firstStoryBubbleId:'));
    });

    test('doldurma balonu örnek anlatı yapılamaz', () {
      final fill = storyBubbles(en)[1];
      expect(fill.act, BubbleAct.fill);
      expect(
        () => exampleInput(fill, ownerRef: 'guest', now: now),
        throwsArgumentError,
      );
    });

    test('örnek kalemi seçilemez (şerit kuralı, L2-062 3.6)', () {
      final input = exampleInput(first, ownerRef: 'guest', now: now);
      final item = StripItem(
        itemId: '${input.inputId}:0:0',
        alternatives: [StripAlternative(_P(), input)],
        verdict: const SourceVerdict(gaps: [], refused: {}, conversions: {}),
        origin: input.origin,
      );
      expect(item.canChoose, isFalse);
      final typed = StripItem(
        itemId: 'typed:0:0',
        alternatives: [
          StripAlternative(
            _P(),
            StoryInput(
              inputId: 'typed',
              text: input.text,
              ownerRef: 'guest',
              writtenAt: now,
            ),
          ),
        ],
        verdict: const SourceVerdict(gaps: [], refused: {}, conversions: {}),
        origin: StoryOrigin.typed,
      );
      // Karşı örnek: aynı kalem yazılmış anlatıdan gelince seçilebilir.
      expect(typed.canChoose, isTrue);
    });
  });
}

class _P extends Proposal {
  @override
  String get kindId => 'probe';
  @override
  int get partIndex => 0;
  @override
  SourceSpan get span => const SourceSpan(0, 1);
  @override
  List<SourcedField> get fields => const [];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}
