// L2-066: balon görünümü. Örnek balonu örnek anlatı verir (kayıt değil),
// doldurma balonu yalnız yazı kutusunu doldurur; kullanılan ya da kapatılan
// balon aynı sahip için bir daha gelmez, başka sahip kendi balonlarını görür.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/story/suggestions/bubble_memory.dart';
import 'package:lifeos/features/story/suggestions/story_bubbles.dart';
import 'package:lifeos/features/story/suggestions/story_suggestions_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FailingMemory implements BubbleMemory {
  @override
  Set<String> closed(String ownerRef) => {};
  @override
  Future<void> close(String ownerRef, String id) async =>
      throw StateError('box closed');
}

void main() {
  final now = DateTime(2026, 11, 9, 10);
  final examples = <StoryInput>[];
  final fills = <String>[];

  setUp(() {
    examples.clear();
    fills.clear();
  });

  Widget host(BubbleMemory memory, String ownerRef, {Key? key}) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: StorySuggestions(
        key: key,
        ownerRef: ownerRef,
        memory: memory,
        now: () => now,
        onExample: examples.add,
        onFill: fills.add,
      ),
    ),
  );

  Finder bubble(String id) => find.byKey(ValueKey('story-bubble-$id'));

  testWidgets('ilk anlatı örnek olarak gösterilir ve kayıt değildir', (
    tester,
  ) async {
    final memory = InMemoryBubbleMemory();
    await tester.pumpWidget(host(memory, 'guest'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(bubble(firstStoryBubbleId), findsOneWidget);
    expect(
      find.text(en.storyBubbleExample(firstStoryText(en))),
      findsOneWidget,
    );

    await tester.tap(bubble(firstStoryBubbleId));
    await tester.pump();
    expect(examples, hasLength(1));
    expect(examples.single.origin, StoryOrigin.example);
    expect(examples.single.text, firstStoryText(en));
    expect(examples.single.ownerRef, 'guest');
    expect(examples.single.appLanguage, 'en');
    expect(fills, isEmpty);
    // Kullanılan balon kapanır, hafızaya yazılır.
    expect(bubble(firstStoryBubbleId), findsNothing);
    expect(memory.closed('guest'), {firstStoryBubbleId});
  });

  testWidgets('doldurma balonu yalnız yazı kutusunu doldurur', (tester) async {
    final memory = InMemoryBubbleMemory();
    await tester.pumpWidget(host(memory, 'guest'));
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.tap(bubble('fill_water'));
    await tester.pump();
    expect(fills, [en.chatExampleWater]);
    expect(examples, isEmpty);
    expect(bubble('fill_water'), findsNothing);
    // Bir sonraki sıradaki balon yerine gelir (en çok üç).
    expect(bubble('fill_sleep'), findsOneWidget);
  });

  testWidgets('kapatılan balon aynı sahibe bir daha gelmez, başkasına gelir', (
    tester,
  ) async {
    final memory = InMemoryBubbleMemory();
    await tester.pumpWidget(host(memory, 'acct:a'));
    await tester.tap(
      find.descendant(
        of: bubble(firstStoryBubbleId),
        matching: find.byTooltip(
          lookupAppLocalizations(const Locale('en')).storyBubbleClose,
        ),
      ),
    );
    await tester.pump();
    expect(bubble(firstStoryBubbleId), findsNothing);
    expect(examples, isEmpty);
    expect(fills, isEmpty);

    // Yeni bir görünüm (yeniden açılış): aynı sahip için yine yok.
    await tester.pumpWidget(host(memory, 'acct:a', key: UniqueKey()));
    expect(bubble(firstStoryBubbleId), findsNothing);
    // Başka sahip kendi balonlarını görür.
    await tester.pumpWidget(host(memory, 'acct:b', key: UniqueKey()));
    expect(bubble(firstStoryBubbleId), findsOneWidget);
  });

  testWidgets('hafıza yazılamasa da balon bu görünümde kapalı kalır', (
    tester,
  ) async {
    await tester.pumpWidget(host(_FailingMemory(), 'guest'));
    await tester.tap(bubble('fill_water'));
    await tester.pump();
    expect(fills, hasLength(1));
    expect(bubble('fill_water'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hepsi kapalıysa boş bir kutu bile çizilmez', (tester) async {
    final memory = InMemoryBubbleMemory();
    final en = lookupAppLocalizations(const Locale('en'));
    for (final b in storyBubbles(en)) {
      await memory.close('guest', b.id);
    }
    await tester.pumpWidget(host(memory, 'guest'));
    expect(find.byType(InputChip), findsNothing);
    expect(find.byType(Wrap), findsNothing);
  });

  testWidgets('installStorySuggestions yüzeyin yuvasını doldurur', (
    tester,
  ) async {
    addTearDown(() => StorySurface.suggestions = null);
    final memory = InMemoryBubbleMemory();
    StorySurface.suggestions = null;
    installStorySuggestions(memory: memory, now: () => now);
    final builder = StorySurface.suggestions!;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (c) => builder(
              c,
              ownerRef: 'guest',
              onExample: examples.add,
              onFill: fills.add,
            ),
          ),
        ),
      ),
    );
    await tester.tap(bubble(firstStoryBubbleId));
    await tester.pump();
    expect(examples.single.origin, StoryOrigin.example);
    expect(examples.single.writtenAt, now);
    expect(memory.closed('guest'), {firstStoryBubbleId});
  });
}
