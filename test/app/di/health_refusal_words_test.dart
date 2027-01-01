// L2-173 — a health value the person did not agree to save: the strip and the
// import say exactly that, never "not valid" or "try again". Through the real
// start of the write gate. Invented values only.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/import/presentation/source_import_flow.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/health_value_gate_fake.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  for (final (kind, text) in <(StoryKind, String)>[
    (MeasureKind(), 'dün 2 litre su içtim'),
    (BodyKind(), 'kilom 80 kg'),
    (VitalsKind(), 'nabzım 72'),
    (WorkoutKind(), 'bugün 30 dakika koştum'),
    (MealKind(), '2 dilim pizza yedim'),
  ]) {
    test('${kind.id}: refused, and the words say so', () async {
      final gate = bindFakeHealthGate();
      final kinds = StoryKinds.forTest([kind]);
      final item = h.items(kinds, text).single;
      final r = await h
          .commit(kinds)
          .choose(item, ownerRefNow: storyBindingOwnerA, now: h.now);
      expect(gate.asked, hasLength(1));
      expect(r.state, StripItemState.open);
      expect((r.note, r.refusal), (StripNote.rejected, kHealthValueNotAllowed));
      for (final loc in AppLocalizations.supportedLocales) {
        final l = lookupAppLocalizations(loc);
        expect(
          StripWords(l, loc.toLanguageTag()).refusal(r.proposal, r.refusal),
          l.healthConsentRefused,
        );
        expect(
          sourceNotSavedText(l, (note: r.note, refusal: r.refusal)),
          l.healthConsentRefused,
        );
      }
    });
  }
}
