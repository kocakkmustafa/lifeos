// FK3 — kişi kartı sözleşmesi (karar 2026-11-02: "Olsun, cihazda").
//
// Kilitler: kart yalnız kullanıcı çipi seçip onaylarsa açılır; aynı ad
// kendiliğinden birleşmez (L2-083), yalnız kişinin seçtiği karta eklenir;
// aynı gün + metin tekrar eklenmez; kartlar sahip başına anahtarda;
// kart şifreli ana kutuda kalır; silmek yalnız kartı kaldırır; K3
// "ilişkiler" kapalıyken ekran kartları göstermez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:io';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';
import 'package:lifeos/features/brain/presentation/people_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

class _TempPath extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async =>
      Directory.systemTemp.createTempSync().path;
}

const _ayse = PersonSuggestion(name: 'Ayşe', isRole: false);
const _annem = PersonSuggestion(name: 'annem', isRole: true);

String Function() _ids() {
  var n = 0;
  return () => 'id${n++}';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('linkPeople', () {
    test('L2-083: a new name opens a card; an equal name never joins a card '
        'by itself, only the card the person picked', () {
      final ids = _ids();
      var cards = linkPeople(
        const [],
        {_ayse, _annem},
        date: DateTime(2026, 11, 1),
        text: "Ayşe'yle kahve içtik, annem aradı",
        newId: ids,
      );
      expect(cards.map((c) => c.name), ['Ayşe', 'annem']);
      expect(cards.last.isRole, isTrue);

      // Another Ayşe, nobody said it is the same one: her own card.
      cards = linkPeople(
        cards,
        {const PersonSuggestion(name: 'AYŞE', isRole: false)},
        date: DateTime(2026, 11, 2),
        text: 'Ayşe ile yürüdük',
        newId: ids,
      );
      expect(cards.map((c) => c.name), ['Ayşe', 'annem', 'AYŞE']);
      expect(cards.first.mentions, hasLength(1));

      // The person picked the first Ayşe: the mention joins that card.
      cards = linkPeople(
        cards,
        {_ayse},
        date: DateTime(2026, 11, 3),
        text: 'Ayşe ile sinema',
        newId: ids,
        into: {'Ayşe': cards.first.id},
      );
      expect(cards, hasLength(3));
      expect(cards.first.mentions.map((m) => m.date), [
        '2026-11-01',
        '2026-11-03',
      ]);
      expect(cards.first.lastSeen, '2026-11-03');
      expect(cards.last.mentions, hasLength(1));
    });

    test('aynı gün + aynı metin tekrar eklenmez; uzun metin kısaltılır', () {
      final long = 'Ayşe ile ${'uzun ' * 60}';
      var cards = linkPeople(
        const [],
        {_ayse},
        date: DateTime(2026, 11, 2),
        text: long,
        newId: _ids(),
      );
      cards = linkPeople(
        cards,
        {_ayse},
        date: DateTime(2026, 11, 2),
        text: long,
        newId: _ids(),
        into: {'Ayşe': cards.single.id},
      );
      expect(cards.single.mentions, hasLength(1));
      expect(
        cards.single.mentions.single.snippet.length,
        lessThanOrEqualTo(kPersonSnippetLength + 1),
      );
    });

    test('L2-083: the same entry linked again without a pick opens no '
        'second card', () {
      final ids = _ids();
      var cards = linkPeople(
        const [],
        {_ayse},
        date: DateTime(2026, 11, 1),
        text: 'Ayşe ile kahve',
        newId: ids,
      );
      cards = linkPeople(
        cards,
        {_ayse},
        date: DateTime(2026, 11, 1),
        text: 'Ayşe ile kahve',
        newId: ids,
      );
      expect(cards, hasLength(1));
      // Another entry of the same name, nobody said it is her: a new card.
      cards = linkPeople(
        cards,
        {_ayse},
        date: DateTime(2026, 11, 2),
        text: 'Ayşe ile yürüdük',
        newId: ids,
      );
      expect(cards, hasLength(2));
    });

    test('JSON gidiş-dönüşü kayıpsız', () {
      final card = linkPeople(
        const [],
        {_annem},
        date: DateTime(2026, 11, 2),
        text: 'annem aradı',
        newId: _ids(),
      ).single;
      final back = PersonCard.fromJson(card.toJson());
      expect(back.toJson(), card.toJson());
    });
  });

  group('PeopleStore (şifreli ana kutu)', () {
    setUpAll(() async {
      PathProviderPlatform.instance = _TempPath();
      final dir = Directory.systemTemp.createTempSync();
      Hive.init(dir.path);
      await HiveService.initForTesting(dir.path);
    });

    test('link yazar, remove yalnız kartı kaldırır', () async {
      const store = PeopleStore();
      await store.link(
        {_ayse, _annem},
        date: DateTime(2026, 11, 2),
        text: "Ayşe'yle buluştum, annem de geldi",
      );
      final cards = store.list();
      expect(cards.map((c) => c.name), ['Ayşe', 'annem']);
      expect(cards.first.id, matches(RegExp(r'^[0-9a-f]{32}$')));

      await store.remove(cards.first.id);
      expect(store.list().map((c) => c.name), ['annem']);
    });

    test(
      'L2-083: remove takes the owner once, at the call: an account '
      'change before the card lock removes nothing of the next owner',
      () async {
        final box = Hive.box<dynamic>('lifeos');
        Map<String, Object?> card(String name) => {
          'id': 'c1',
          'name': name,
          'isRole': false,
          'createdAt': '2026-10-01T00:00:00.000Z',
          'mentions': <Object>[],
        };
        addTearDown(() async {
          await box.delete(PeopleStore.keyOf('r1'));
          await box.delete(PeopleStore.keyOf('r2'));
        });
        await box.put(PeopleStore.keyOf('r1'), [card('Bir')]);
        await box.put(PeopleStore.keyOf('r2'), [card('İki')]);
        var calls = 0;
        // The first look at the owner is r1's; any later one would be r2's.
        final store = PeopleStore(
          scope: () => calls++ == 0 ? 'r1' : 'r2',
          legacyOwner: (_) => null,
        );
        await store.remove('c1');
        expect(store.list(scope: 'r1'), isEmpty);
        expect(store.list(scope: 'r2').map((c) => c.name), ['İki']);
      },
    );

    test('L2-083: one key per owner; the bare 1.6.1 card goes to the owner of '
        'the old memory only, taken over at its first change', () async {
      final box = Hive.box<dynamic>('lifeos');
      final old = [
        {
          'id': 'bare1',
          'name': 'Eski',
          'isRole': false,
          'createdAt': '2026-10-01T00:00:00.000Z',
          'mentions': <Object>[],
        },
      ];
      await box.put(PeopleStore.legacyKey, old);
      var who = 'u1';
      // The old memory belongs to u1 (decided as for the memory facts).
      final store = PeopleStore(scope: () => who, legacyOwner: (_) => 'u1');
      expect(store.list().map((c) => c.name), ['Eski']);
      await store.link({_ayse}, date: DateTime(2026, 11, 2), text: 'Ayşe');
      expect(box.containsKey(PeopleStore.legacyKey), isFalse);
      expect(store.list().map((c) => c.name), ['Eski', 'Ayşe']);
      who = 'u2';
      expect(store.list(), isEmpty, reason: 'u1\'s card is not u2\'s');
      await store.link({_annem}, date: DateTime(2026, 11, 2), text: 'annem');
      expect(store.list().map((c) => c.name), ['annem']);
      expect(store.list(scope: 'u1').map((c) => c.name), ['Eski', 'Ayşe']);

      // The directory of a story: only the owner's own cards.
      const dir = PeopleEntityDirectory(PeopleStore());
      expect((await dir.entitiesOf('acct:u1')).map((e) => (e.kind, e.label)), [
        (EntityKind.person, 'Eski'),
        (EntityKind.person, 'Ayşe'),
      ]);
      expect(await dir.entitiesOf('acct:nobody'), isEmpty);
      // Two cards of one name are two candidates, never one.
      who = 'u1';
      await store.link(
        {const PersonSuggestion(name: 'Ayşe', isRole: false)},
        date: DateTime(2026, 11, 3),
        text: 'başka bir Ayşe',
      );
      final both = await dir.entitiesOf('acct:u1');
      expect(both.map((e) => e.label), ['Eski', 'Ayşe', 'Ayşe']);
      expect(both.map((e) => e.id).toSet(), hasLength(3));
      expect(entityMentionIn('Ayşe ile kahve', both)!.candidates, hasLength(2));
      who = 'u2';
      expect(await dir.entitiesOf('someone'), isEmpty);

      // Erasing u1 removes u1's cards, the taken-over one with them.
      expect(await PeopleStore.deleteScope(box, 'u1'), 1);
      expect(store.list(scope: 'u1'), isEmpty);
      expect(store.list(scope: 'u2').map((c) => c.name), ['annem']);
      expect(await PeopleStore.deleteScope(box, 'u1'), 0);
    });

    test('L2-083: the 1.6.1 cards of a guest phone are edited in place by the '
        'guest and never shown to an account without the move', () async {
      final box = Hive.box<dynamic>('lifeos');
      await box.put(PeopleStore.legacyKey, [
        {
          'id': 'bare2',
          'name': 'Eski',
          'isRole': false,
          'createdAt': '2026-10-01T00:00:00.000Z',
          'mentions': <Object>[],
        },
      ]);
      addTearDown(() => box.delete(PeopleStore.legacyKey));
      var who = 'guest';
      final store = PeopleStore(scope: () => who, legacyOwner: (_) => 'guest');
      await store.link(
        {const PersonSuggestion(name: 'Eski', isRole: false)},
        date: DateTime(2026, 11, 4),
        text: 'Eski ile yürüdük',
        into: const {'Eski': 'bare2'},
      );
      expect(
        store.list().firstWhere((c) => c.id == 'bare2').mentions,
        hasLength(1),
      );
      expect(
        (box.get(PeopleStore.legacyKey) as List).single['mentions'],
        hasLength(1),
      );
      who = 'acct-x';
      expect(store.list(), isEmpty);
      await store.link({_ayse}, date: DateTime(2026, 11, 4), text: 'Ayşe');
      expect(box.get(PeopleStore.legacyKey), hasLength(1));
    });

    test(
      'L2-083: an account change reads the cards of the new owner',
      () async {
        final box = Hive.box<dynamic>('lifeos');
        await box.put(PeopleStore.keyOf('w1'), [
          {
            'id': 'w1card',
            'name': 'Bir',
            'isRole': false,
            'createdAt': '2026-10-01T00:00:00.000Z',
            'mentions': <Object>[],
          },
        ]);
        ScopeService.setCurrentUserId('w1');
        addTearDown(() => ScopeService.setCurrentUserId(null));
        final c = ProviderContainer();
        addTearDown(c.dispose);
        expect(c.read(personCardsProvider).map((p) => p.name), ['Bir']);
        ScopeService.setCurrentUserId('w2');
        expect(c.read(personCardsProvider), isEmpty);
      },
    );

    test('boş seçim hiçbir şey yazmaz', () async {
      const store = PeopleStore();
      final before = store.list().length;
      await store.link(const {}, date: DateTime(2026, 11, 2), text: 'x');
      expect(store.list(), hasLength(before));
    });
  });

  group('Onay kartı kişi çipleri', () {
    Future<Set<PersonSuggestion>?> open(
      WidgetTester tester, {
      required bool selectAyse,
    }) async {
      Set<PersonSuggestion>? chosen;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => CaptureConfirmSheet.show(
                    context,
                    [
                      CaptureCandidate.fromCapturedEntry(
                        const CapturedEntry(
                          type: CaptureType.water,
                          raw: 'su 500',
                          amount: 500,
                          unit: 'ml',
                        ),
                        createdAt: DateTime(2026, 11, 8),
                      ),
                    ],
                    people: const [_ayse, _annem],
                    onPeopleChosen: (p) => chosen = p,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final chips = find.byType(FilterChip);
      expect(chips, findsNWidgets(2));
      for (final c in tester.widgetList<FilterChip>(chips)) {
        expect(c.selected, isFalse, reason: 'varsayılan seçili değil');
      }
      if (selectAyse) {
        await tester.tap(find.byKey(const ValueKey('person-Ayşe')));
        await tester.pumpAndSettle();
      }
      final apply = find.byType(LifeButton);
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pumpAndSettle();
      return chosen;
    }

    testWidgets('seçilmeyen çip kart açmaz', (tester) async {
      expect(await open(tester, selectAyse: false), isNull);
    });

    testWidgets('yalnız seçilen kişi döner', (tester) async {
      expect(await open(tester, selectAyse: true), {_ayse});
    });
  });

  group('Kişiler ekranı', () {
    Future<void> pump(
      WidgetTester tester, {
      required bool relationships,
    }) async {
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('relationships'): relationships,
      });
      final card = linkPeople(
        const [],
        {_ayse},
        date: DateTime(2026, 11, 2),
        text: "Ayşe'yle kahve",
        newId: () => 'c1',
      ).single;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            personCardsProvider.overrideWithValue([card]),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PeopleScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('ilişkiler açıkken kart görünür', (tester) async {
      await pump(tester, relationships: true);
      expect(find.byKey(const ValueKey('person-card-c1')), findsOneWidget);
      expect(find.byKey(const ValueKey('people-intro')), findsOneWidget);
    });

    testWidgets('ilişkiler kapalıyken kart gizli, açıklama görünür', (
      tester,
    ) async {
      await pump(tester, relationships: false);
      expect(find.byKey(const ValueKey('person-card-c1')), findsNothing);
      expect(find.byKey(const ValueKey('people-off')), findsOneWidget);
    });
  });

  test('K3 kapalıyken öneri motoru boş döner', () {
    expect(
      suggestPeople("Ayşe'yle buluştum", enabledSensitive: const {'health'}),
      isEmpty,
    );
  });
}
