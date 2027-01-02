// L2-195 — the separate mark U+0302 behind a letter is read like the joined
// letter by the quick entry, the money sentences and names of the story card
// and the offline chat readers. What is kept stays as it was typed.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_subscription.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/text/circumflex_mark.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/features/chat/local_lifestyle_intent.dart';

import '../../support/amount_measurement.dart';

final now = DateTime(2026, 12, 23, 10);
const _letters = {
  'â': 'a',
  'î': 'i',
  'û': 'u',
  'ê': 'e',
  'ô': 'o',
  'Â': 'A',
  'Î': 'I',
};

/// [s] with every circumflex letter typed as letter and separate mark.
String apart(String s) => s
    .split('')
    .map((c) => _letters[c] == null ? c : '${_letters[c]}$circumflexMark')
    .join();

void main() {
  const sentences = [
    ('tr', 'ruh hâli 3'),
    ('tr', 'RUH HÂLİ 3'),
    ('tr', 'ruh hâlim 4'),
    ('tr', '7 saat uyudum ruh hâli 4'),
    ('tr', 'ruh hâlim kötü, 200 TL markete'),
    ('tr', 'mîde ilacı 120 TL'),
    ('tr', 'dükkân kirası 5000 TL ödedim'),
    ('tr', 'kâğıt havlu 50 lira'),
    ('tr', 'hissede 500 TL kâr ettim'),
    ('pt', 'assinatura da Netflix 10 € por mês'),
    ('pt', r'a chefe me soltou um bônus de R$ 250'),
    ('fr', "j'ai payé l'hôtel 120 €"),
  ];
  for (final (lang, text) in sentences) {
    test('$lang: "$text" is the same record in both readers', () {
      for (final read in [amountsOfQuickEntry, amountsOnCard]) {
        final joined = read(text, lang), typed = read(apart(text), lang);
        expect(typed.records, joined.records);
        expect(typed.asked, joined.asked);
      }
      final parts = parseCaptureCandidates(
        apart(text),
        now: now,
        languageCode: lang,
      );
      for (final c in parts) {
        expect(apart(text), contains(c.raw), reason: 'as typed');
      }
    });
  }

  test('a mood in any spelling, its words kept as typed', () {
    for (final s in ['ruh ha\u0302li 3', 'RUH HA\u0302L\u0130 3']) {
      final e = parseQuickCapture(s).single;
      expect((e.type, e.amount, e.raw), (CaptureType.mood, 3, s));
      final c = parseCaptureCandidates(s, now: now).single;
      expect((c.kind, c.raw), (CandidateKind.mood, s));
    }
  });

  test('the name of a subscription keeps its mark', () {
    final typed = apart('Kâğıt Dergi aboneliğim aylık 50 TL');
    final s = captureSubscriptionOf(typed, languageCode: 'tr');
    expect(s?.name, apart('Kâğıt Dergi'));
  });

  test('names of a goal, a budget and a share are read and kept', () {
    for (final (kind, text, name) in <(StoryKind, String, String)>[
      (
        FinanceGoalKind(),
        'dükkân için 200.000 TL biriktirmek istiyorum',
        'dükkân',
      ),
      (BudgetKind(), 'kâğıt için aylık 500 TL bütçe', 'kâğıt'),
      (PortfolioKind(), "100 adet Lâmba hissesi aldım 4.500 TL'ye", 'Lâmba'),
    ]) {
      List<Object?> read(String t) => [
        for (final i in proposeStory(
          StoryInput(
            inputId: 'i',
            text: t,
            ownerRef: 'acct:a',
            writtenAt: now,
            appLanguage: 'tr',
            profileCurrency: 'TRY',
          ),
          [kind],
          now: now,
        ))
          for (final f in i.proposal.fields) '${f.key}: ${f.value}',
      ];
      final joined = read(text);
      expect(joined.join(), contains(name), reason: text);
      expect(
        read(apart(text)).map((v) => joinedCircumflex('$v')),
        joined,
        reason: text,
      );
      expect(read(apart(text)).join(), contains(apart(name)), reason: text);
    }
  });

  test('the offline chat readers: habit, thanks, medicine, film, change', () {
    LocalLifeParse life(String s) => parseLocalLife(apart(s));
    expect(
      life('alışkanlık ekle: Kâğıt topla').habitAdds.single.name,
      apart('Kâğıt topla'),
    );
    expect(
      life('şükran: güzel rüzgâr').gratitudes.single.text,
      apart('güzel rüzgâr'),
    );
    expect(
      life('Hâlim ilacına başladım 5 mg günde 1').meds.map((m) => m.dose),
      parseLocalLife(
        'Hâlim ilacına başladım 5 mg günde 1',
      ).meds.map((m) => m.dose),
    );
    expect(
      parseLocalLife(
        apart('kâğıt topladım, yaptım'),
        habits: const [HabitInfo('h1', 'Kâğıt topladım')],
      ).habitDones.single.habitId,
      'h1',
    );
    final film = parseLocalLifestyle(apart('Kâğıt filmini izledim'));
    expect(film.candidates.single.title, apart('Kâğıt'));
    expect(
      parseLocalEdit(apart('ruh hâli kaydını sil'))?.kind,
      parseLocalEdit('ruh hâli kaydını sil')?.kind,
    );
    expect(pickEditChoice(apart('kâğıt'), ['Kâğıt', 'Su']), 0);
  });
}
