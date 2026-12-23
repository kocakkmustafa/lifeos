// L2-066: ilk anlatı balonu uçtan uca. Örnek anlatı şeritte iki alanın
// kalemlerini gösterir (para ve uyku), ama hiçbiri seçilemez ve seçim
// denemesi günlüğe tek satır bile yazmaz (requests/L2-062.md 3.6). Karşı
// örnek: aynı cümle yazılmış anlatı olarak gelince seçilir ve yazılır.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/suggestions/story_bubbles.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../../support/story/fake_finance_family.dart';

void main() {
  final now = DateTime(2026, 3, 10, 21);
  late AppDatabase db;
  late StoryKinds kinds;
  late String owner;

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => owner,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => DriftJournaledWriter(
      db,
      families: {'finance_tx': FakeFinanceFamily(db)},
    ),
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    kinds = StoryKinds.forTest([
      ExpenseKind(port: FakeExpensePort(db)),
      MeasureKind(),
    ]);
    ScopeService.setCurrentUserId('synthetic-a');
    owner = activeOwnerRef();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  // Örnek tutarın para birimi dile göre (test/l10n/chat_examples_parser_test).
  const currencyOf = <String, String>{
    'en': 'USD',
    'es-419': 'USD',
    'ar': 'USD',
    'de': 'EUR',
    'fr': 'EUR',
    'it': 'EUR',
    'ja': 'JPY',
    'ko': 'KRW',
    'hi': 'INR',
    'zh-Hans': 'CNY',
    'pt-BR': 'BRL',
    'id': 'IDR',
    'pl': 'PLN',
    'tr': 'TRY',
  };
  for (final locale in AppLocalizations.supportedLocales) {
    final lang = locale.languageCode;
    final currency = currencyOf[locale.toLanguageTag()];
    if (currency == null) continue; // es, pt, zh: takma adlar
    test(
      '${locale.toLanguageTag()}: örnek iki alan gösterir, hiçbir şey yazılmaz',
      () async {
        final l = lookupAppLocalizations(locale);
        final bubble = storyBubbles(l).first;
        final example = StoryInput(
          inputId: exampleInput(bubble, ownerRef: owner, now: now).inputId,
          text: bubble.text,
          ownerRef: owner,
          writtenAt: now,
          origin: StoryOrigin.example,
          appLanguage: lang,
          profileCurrency: currency,
        );
        final items = proposeStory(example, kinds.all, now: now);
        expect(
          items.map((i) => i.proposal.kindId).toSet(),
          containsAll(['expense', 'measure']),
          reason: bubble.text,
        );
        for (final item in items) {
          expect(item.canChoose, isFalse);
          final tried = await commit().choose(
            item,
            ownerRefNow: owner,
            now: now,
          );
          expect(tried.note, StripNote.rejected);
          expect(tried.state, isNot(StripItemState.saved));
          expect(tried.journalId, isNull);
        }
        expect(await db.select(db.writeJournals).get(), isEmpty);

        // Karşı örnek: aynı cümle yazılmış anlatıysa para kalemi yazılır.
        final typed = StoryInput(
          inputId: 'typed-1',
          text: bubble.text,
          ownerRef: owner,
          writtenAt: now,
          appLanguage: lang,
          profileCurrency: currency,
        );
        final money = proposeStory(
          typed,
          kinds.all,
          now: now,
        ).firstWhere((i) => i.proposal.kindId == 'expense');
        expect(money.canChoose, isTrue);
        final saved = await commit().choose(
          money,
          ownerRefNow: owner,
          now: now,
        );
        expect(saved.state, StripItemState.saved);
        expect(await db.select(db.writeJournals).get(), hasLength(1));
      },
    );
  }
}
