// Ürün sınırları (Y1–Y12): başka testin tutmadığı dört kural.
// Kural -> koruyan test haritası: tool/policy/y_rules.json (tool/policy_check.py doğrular).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Yapay aciliyet: geri sayım ya da "son şans" dili. Deneme bitiş tarihi
/// ("{date} · 2 gün kaldı") mağazadaki gerçek tarihtir, aciliyet sayılmaz.
final _urgencyText = RegExp(
  r'only today|today only|last chance|limited[- ]time|hurry|act now|'
  r"don.t miss|offer (?:ends|expires)|limited offer|ends in \d|"
  r'son şans|son fırsat|sınırlı süre|bugüne özel|acele et|fırsatı kaçırma|'
  r'teklif bitiyor|\bson \d+ (?:saniye|dakika|saat|gün)|'
  r'letzte chance|nur heute|zeitlich begrenzt|begrenztes angebot|'
  r'dernière chance|offre limitée|durée limitée|'
  r'última oportunidad|oferta limitada|tiempo limitado|solo hoy|'
  r'última chance|tempo limitado|só hoje|'
  r'ultima occasione|offerta limitata|tempo limitato|solo oggi|'
  r'kesempatan terakhir|waktu terbatas|hanya hari ini|'
  r'ostatnia szansa|ograniczona oferta|tylko dziś|'
  r'期間限定|本日限り|ラストチャンス|기간 한정|한정 기간|오늘만|마지막 기회|'
  r'限时|最后机会|仅限今天|सीमित समय|आखिरी मौका|केवल आज|'
  r'لفترة محدودة|الفرصة الأخيرة|اليوم فقط',
  caseSensitive: false,
);

/// Ödeme ekranında zamanlayıcı yoktur; eklenirse gerekçesi incelenmeli.
final _urgencyCode = RegExp(
  r'\bTimer\b|Stream\.periodic|\bTicker\b|countdown|geri ?say[ıi]m',
  caseSensitive: false,
);

final _paywallKey = RegExp(
  r'^(pw\d*[A-Z]|paywall|miscPaywall|onb2Pro|onb2ContinueFree|premium|'
  r'subscription|entitlement|restorePurchases)',
);

void main() {
  group('Y3: özet silinince temel kayıt kalır', () {
    late Directory dir;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      dir = Directory.systemTemp.createTempSync('y3_guard');
      await HiveService.initForTesting(dir.path);
    });
    tearDown(() async {
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    test('türetilmiş olgu ve kişi kartı silinir, günlük kayıt ve ölçüm '
        'değişmez', () async {
      final day = DateTime(2026, 11, 2, 9);
      await HiveService.addDailyLog({
        'id': 'log1',
        'text': 'Ayşe ile yürüdüm, iyi uyudum',
        'timestamp': day.toIso8601String(),
      });
      await HiveService.writeTrackerEntry('entry1', {
        'id': 'entry1',
        'trackerId': 'sleep',
        'value': 7.5,
        'date': day.toIso8601String(),
      });
      final facts = MemoryFactsService();
      await facts.syncDerived([
        MemoryFact(
          id: 'derived:sleep__mood',
          content: 'Sleep and mood move together.',
          category: 'insight',
          confidence: 0.9,
          addedAt: day.toIso8601String(),
          derivedKey: 'sleep__mood',
          sourceRefs: const ['sleep', 'mood'],
        ),
      ]);
      const people = PeopleStore();
      await people.link(
        {const PersonSuggestion(name: 'Ayşe', isRole: false)},
        date: day,
        text: 'Ayşe ile yürüdüm',
      );
      String base() => jsonEncode([
        HiveService.readDailyLogs(day),
        HiveService.readEntry('entry1'),
      ]);
      final before = base();
      expect(before, allOf(contains('iyi uyudum'), contains('7.5')));
      expect(facts.all(), hasLength(1));
      expect(people.list(), hasLength(1));

      expect(await facts.delete('derived:sleep__mood'), isTrue);
      await people.remove(people.list().single.id);

      expect(facts.all(), isEmpty);
      expect(people.list(), isEmpty);
      expect(base(), before);
    });
  });

  group('Y7: ödeme ekranında yapay geri sayım yok', () {
    test('kaynakta zamanlayıcı, metinde aciliyet dili yok', () {
      final sources = Directory('lib/features/paywall')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();
      expect(sources, isNotEmpty);
      final hits = <String>[
        for (final f in sources)
          for (final m in _urgencyCode.allMatches(f.readAsStringSync()))
            '${f.path}: ${m[0]}',
      ];
      final arbs = Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList();
      expect(arbs, hasLength(17));
      for (final file in arbs) {
        final lang = file.path.split('app_').last;
        final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final texts = arb.entries.where((e) => _paywallKey.hasMatch(e.key));
        expect(texts.length, greaterThan(20), reason: lang);
        hits.addAll([
          for (final e in texts)
            if (e.value is String && _urgencyText.hasMatch(e.value as String))
              '$lang ${e.key}',
        ]);
      }
      expect(hits, isEmpty);
    });

    test('kalıplar gerçekten yakalar (pozitif kontrol)', () {
      for (final bad in [
        'Last chance: 50% off',
        'Limited-time offer',
        'Offer ends in 09:59',
        'Son şans!',
        'Sınırlı süre için indirim',
        'Limited offer',
        'Ends in 09:59',
        'Son 10 dakika',
        'Letzte Chance',
        'Offre limitée',
        '期間限定',
        'Última oportunidad',
        'Última chance',
        'Offerta limitata',
        'Waktu terbatas',
        'Ostatnia szansa',
        '기간 한정',
        '限时优惠',
        'सीमित समय',
        'لفترة محدودة',
      ]) {
        expect(_urgencyText.hasMatch(bad), isTrue, reason: bad);
      }
      expect(_urgencyCode.hasMatch('Timer.periodic(oneSecond, tick)'), isTrue);
      expect(_urgencyCode.hasMatch('OfferCountdown()'), isTrue);
      expect(_urgencyText.hasMatch('{date} · 2 days left'), isFalse);
    });
  });

  group('Y10: uygulama kimliği sabit', () {
    // Kimlik değişirse mağaza bunu yeni uygulama sayar: eski kurulum
    // güncellenmez, abonelik ve yerel veri taşınmaz.
    const id = 'com.mustafakaankocak.lifeos';

    test('Android applicationId ve iOS paket kimliği değişmez', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(
        RegExp(
          r'^\s*applicationId\s*=\s*"([^"]+)"',
          multiLine: true,
        ).allMatches(gradle).map((m) => m[1]),
        [id],
      );
      expect(gradle, isNot(contains('applicationIdSuffix')));
      final ios = File(
        'ios/Runner.xcodeproj/project.pbxproj',
      ).readAsStringSync();
      final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = "?([^";]+)"?;')
          .allMatches(ios)
          .map((m) => m[1]!)
          .where((i) => !i.endsWith('.RunnerTests'))
          .toList();
      expect(ids.where((i) => i == id), hasLength(3));
      expect(ids.toSet(), {id, '$id.LifeOSWidget'});
    });
  });

  group('Y12: ton seçilir ve kalır', () {
    test('her ton seçilebilir, yeniden açılışta korunur', () async {
      SharedPreferences.setMockInitialValues({});
      final dir = Directory.systemTemp.createTempSync('y12_guard');
      addTearDown(() async {
        await Hive.close();
        dir.deleteSync(recursive: true);
      });
      await HiveService.initForTesting(dir.path);
      expect(MentorPersonaService.currentSync(), MentorPersona.calm);
      for (final p in MentorPersona.values.reversed) {
        await MentorPersonaService.setPersona(p);
        await HiveService.initForTesting(dir.path);
        expect(MentorPersonaService.currentSync(), p);
      }
      // Tonun kullanıcıya ulaştığı yer: hatırlatma metinleri farklıdır.
      final l10n = lookupAppLocalizations(const Locale('tr'));
      expect({
        l10n.routineReminderBodyCalm,
        l10n.routineReminderBodyTough,
        l10n.routineReminderBodyStoic,
      }, hasLength(MentorPersona.values.length));
    });
  });
}
