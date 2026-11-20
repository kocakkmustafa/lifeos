// LIFE-UI-10 — AI kapalıyken sohbetten yaşam tarzı kaydı (izlenen/okunan/
// oynanan/hobi): onay kartı, onaysız yazım yok, yazılan kayıt ekranın okuduğu
// sağlayıcıda görünür, silme tek onay kartıyla, yanlış-pozitif yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_lifestyle_intent.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _MemLifestyle implements ChatLifestyleStore {
  final items = <LifestyleActivity>[];
  int adds = 0;
  int deletes = 0;
  @override
  List<LifestyleActivity> all() => List.of(items);
  @override
  Future<void> add(LifestyleActivity a) async {
    adds++;
    items.add(a);
  }

  @override
  Future<void> delete(String id) async {
    deletes++;
    items.removeWhere((e) => e.id == id);
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.life, this.mem, this.container);
  final _MemLifestyle life;
  final _Mem mem;
  final ProviderContainer container;
}

Future<_Env> _pump(WidgetTester tester, {String lang = 'tr'}) async {
  final life = _MemLifestyle();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      chatLifestyleStoreProvider.overrideWithValue(life),
      // Ekranın okuduğu sağlayıcı: bellekteki depoya bağlı (gerçek okuma yolu
      // `lifestyleActivitiesProvider`; Hive okuması ayrı testte).
      lifestyleActivitiesProvider.overrideWith((ref) => life.all()),
      aiGatewayClientProvider.overrideWith((ref) {
        network = true;
        throw StateError('AI kapalıyken ağ istemcisi okunmamalı');
      }),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(() => expect(network, isFalse));
  await tester.pumpWidget(_app(container, const ChatPage(), lang));
  await tester.pumpAndSettle();
  return _Env(life, mem, container);
}

Widget _app(ProviderContainer c, Widget home, String lang) =>
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

LifestyleCandidate _one(String t) {
  final r = parseLocalLifestyle(t);
  expect(r.candidates, hasLength(1), reason: t);
  return r.candidates.single;
}

void main() {
  group('ayrıştırıcı (saf)', () {
    test('TR/EN doğal cümleler', () {
      var c = _one('dün Inception izledim');
      expect(c.category, ActivityCategory.watch);
      expect(c.status, ActivityStatus.completed);
      expect(c.title, 'Inception');
      expect(c.yesterday, isTrue);
      c = _one("Dune'u okumaya başladım");
      expect(c.category, ActivityCategory.read);
      expect(c.status, ActivityStatus.inProgress);
      expect(c.title, 'Dune');
      c = _one('bu hafta satranç oynadım');
      expect(c.category, ActivityCategory.play);
      expect(c.status, ActivityStatus.completed);
      expect(c.title, 'satranç');
      expect(c.yesterday, isFalse);
      c = _one('I watched Severance');
      expect(c.category, ActivityCategory.watch);
      expect(c.title, 'Severance');
      c = _one("I'm reading Dune");
      expect(c.status, ActivityStatus.inProgress);
      expect(c.title, 'Dune');
      c = _one('Fight Club filmini izledim');
      expect(c.title, 'Fight Club');
      c = _one('I watched the movie Inception');
      expect(c.title, 'Inception');
      expect(_one('I watched Squid Game').title, 'Squid Game');
      expect(_one('I watched Game of Thrones').title, 'Game of Thrones');
      expect(
        _one('Severance izlemeye başladım').status,
        ActivityStatus.inProgress,
      );
      expect(_one('I finished reading Dune').status, ActivityStatus.completed);
      expect(_one('yesterday I played Elden Ring').yesterday, isTrue);
    });

    test('hobi', () {
      var c = _one('yeni hobi: fotoğrafçılık');
      expect(c.category, ActivityCategory.hobby);
      expect(c.title, 'fotoğrafçılık');
      c = _one('hobby: pottery');
      expect(c.category, ActivityCategory.hobby);
      expect(c.title, 'pottery');
      expect(_one('my new hobby is chess').title, 'chess');
    });

    test('ad yoksa sorulur, aday yok', () {
      for (final t in [
        'film izledim',
        'I watched a movie',
        'bu akşam bir dizi izledim',
        'oyun oynadım',
        'okudum',
        "I'm reading",
      ]) {
        final r = parseLocalLifestyle(t);
        expect(r.candidates, isEmpty, reason: t);
        expect(r.askTitle, isTrue, reason: t);
      }
    });

    test('birden çok parça: hiçbiri yazılmaz', () {
      var r = parseLocalLifestyle('Inception izledim, Dune okudum');
      expect(r.candidates, isEmpty);
      expect(r.mixed, hasLength(2));
      r = parseLocalLifestyle('Inception ve Dune izledim');
      expect(r.candidates, isEmpty);
      expect(r.askTitle, isTrue);
    });

    test('yanlış-pozitif: soru, gelecek, olumsuz, alışkanlık, başkası', () {
      for (final t in [
        'film izlemek güzel',
        'kitap okumak iyi bir alışkanlık',
        'oyun oynamak eğlenceli',
        'her gün kitap okuyorum',
        'yarın film izleyeceğim',
        'Inception izledim mi?',
        'filmi izlemedim',
        'Dune okumadım',
        'geçen hafta Dune izledim',
        'çocuğumla oyun oynadım',
        'arkadaşımla film izledim',
        'tahlil sonuçlarımı okudum',
        'I like watching movies',
        'I will watch Dune tomorrow',
        "I don't read books",
        'I read books every day',
        'my mom watched Dune',
        'read this article',
        'watching movies is fun',
        'Ali ile Inception izledim',
        'merhaba nasılsın',
        'yeni hobi yok',
      ]) {
        final r = parseLocalLifestyle(t);
        expect(r.recognized, isFalse, reason: t);
      }
    });
  });

  group('sohbet', () {
    testWidgets('TR: kart, ret yazmaz, onay TEK kayıt, ekran okur', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'dün Inception izledim');
      expect(find.text('Onayla'), findsOneWidget);
      expect(find.textContaining('Inception'), findsWidgets);
      expect(e.life.adds, 0);
      // Ret: Düzelt kartı kapatır, hiçbir şey yazılmaz.
      await _tap(tester, 'Düzelt');
      expect(e.life.adds, 0);
      expect(e.life.items, isEmpty);

      await _send(tester, 'dün Inception izledim');
      await _tap(tester, 'Onayla');
      expect(e.life.adds, 1);
      final a = e.life.items.single;
      expect(a.title, 'Inception');
      expect(a.category, ActivityCategory.watch);
      expect(a.status, ActivityStatus.completed);
      expect(a.completedAt, isNotNull);
      expect(
        DateTime.now().difference(a.completedAt!).inHours,
        inInclusiveRange(23, 25),
      );
      // Ekranın okuduğu sağlayıcı yeni kaydı gösterir (invalidate sonrası).
      expect(
        e.container.read(lifestyleActivitiesProvider).map((x) => x.title),
        ['Inception'],
      );
      await tester.pumpWidget(
        _app(e.container, const LifestyleActivitiesScreen(), 'tr'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inception'), findsOneWidget);
      expect(find.text('Bitti'), findsOneWidget);
    });

    testWidgets('EN: kitap devam ediyor; aynı ad ikinci kart üretmez', (
      tester,
    ) async {
      final e = await _pump(tester, lang: 'en');
      await _send(tester, "I'm reading Dune");
      await _tap(tester, 'Approve');
      expect(e.life.items.single.status, ActivityStatus.inProgress);
      expect(e.life.items.single.category, ActivityCategory.read);
      expect(e.life.items.single.completedAt, isNull);
      await _send(tester, 'I started reading Dune');
      expect(find.text('Approve'), findsNothing);
      expect(e.life.adds, 1);
    });

    testWidgets('belirsiz mesaj: kart yok, yazım yok, soru', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'film izledim');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('Adı anlayamadım'), findsOneWidget);
      await _send(tester, 'film izlemek güzel');
      expect(find.text('Onayla'), findsNothing);
      expect(e.life.adds, 0);
    });

    testWidgets('sil: onaysız silinmez, onayda kayıt gider, ikinci kez yok', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'Severance izlemeye başladım');
      await _tap(tester, 'Onayla');
      await _send(tester, 'Severance kaydını sil');
      expect(find.text('Sil'), findsOneWidget);
      expect(e.life.deletes, 0);
      expect(e.life.items, hasLength(1));
      await _tap(tester, 'Sil');
      expect(e.life.items, isEmpty);
      expect(e.container.read(lifestyleActivitiesProvider), isEmpty);
      await _send(tester, 'Severance kaydını sil');
      expect(find.text('Sil'), findsNothing);
      expect(find.textContaining('bulamadım'), findsWidgets);
    });

    testWidgets('sil: "son kaydı sil" ve sildikten sonra iptal', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'bu hafta satranç oynadım');
      await _tap(tester, 'Onayla');
      await _send(tester, 'son kaydı sil');
      expect(find.text('Sil'), findsOneWidget);
      await _send(tester, 'iptal');
      expect(e.life.items, hasLength(1));
      expect(e.life.deletes, 0);
    });

    testWidgets('düzeltme kapsam dışı: gerekçeli ret, kayıt değişmez', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'Dune kitabını okudum');
      await _tap(tester, 'Onayla');
      await _send(tester, 'kitabı 3 yıldız yap');
      expect(find.textContaining('düzeltemiyorum'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      expect(e.life.items.single.title, 'Dune');
    });
  });
}
