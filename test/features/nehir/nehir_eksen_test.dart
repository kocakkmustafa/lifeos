// LIFE-UX-05a: NehirOkumaModeli (salt-okuma), NehirEksen, Gün sonu, Hızlı
// kayıt (ikincil katman), W1 + W11.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_eksen.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'nehir_test_harness.dart';

final _tr = nehirTr;
final _c = NehirC(lookupAppLocalizations(const Locale('tr')));

class _SahteGunluk extends JournalProvider {
  _SahteGunluk(this.yazilan, {this.basari = true});
  final List<JournalEntry> yazilan;
  final bool basari;

  @override
  Future<bool> addEntry(JournalEntry entry) async {
    if (basari) yazilan.add(entry);
    return basari;
  }
}

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

NehirSatir _saatli(String ad, int saat, int dk) => NehirSatir(
  id: 'x:$ad',
  baslik: ad,
  durum: NehirDurum.cihazdan,
  saatDk: saat * 60 + dk,
);

void main() {
  group('NehirOkumaModeli (saf, salt-okuma)', () {
    final bugun = DateTime(2026, 11, 9, 11, 42);
    final key = nehirGunAnahtari(bugun);
    final indeks = NehirIndeks(
      ekSatirlar: {
        key: [
          _saatli('Koşu', 8, 10),
          _saatli('Akşam yürüyüşü', 19, 0),
          _saatli('Kahve', 9, 30),
        ],
      },
      adaylar: [
        onayliAday(
          CandidateKind.appointment,
          'Diş randevusu',
          DateTime(2026, 11, 9),
        ),
        onayliAday(
          CandidateKind.appointment,
          'Yarın randevu',
          DateTime(2026, 11, 10),
        ),
      ],
    );

    test(
      'saatli satırlar zaman sıralı: şimdiden önce Geçmiş, sonra Sonraki',
      () {
        final m = NehirOkumaModeli.olustur(
          indeks: indeks,
          gun: bugun,
          simdi: bugun,
        );
        expect(m.bugunMu, isTrue);
        expect(m.simdiDk, 11 * 60 + 42);
        expect(m.gecmis.map((r) => r.baslik), ['Koşu', 'Kahve']);
        expect(m.sonraki.map((r) => r.baslik), ['Akşam yürüyüşü']);
      },
    );

    test('saatsiz satır Gün içi kalır; saat uydurulmaz', () {
      final m = NehirOkumaModeli.olustur(
        indeks: indeks,
        gun: bugun,
        simdi: bugun,
      );
      expect(m.gunIci.map((r) => r.baslik), ['Diş randevusu']);
      expect(m.gunIci.every((r) => r.saatDk == null), isTrue);
      expect(m.yarinSayisi, 1);
    });

    test('bugün değilse Şimdi çizgisi yok, yarın sayısı yok', () {
      final m = NehirOkumaModeli.olustur(
        indeks: indeks,
        gun: DateTime(2026, 11, 9),
        simdi: DateTime(2026, 11, 12, 10),
      );
      expect(m.bugunMu, isFalse);
      expect(m.simdiDk, isNull);
      expect(m.sonraki, isEmpty);
      expect(m.gecmis.length, 3);
      expect(m.yarinSayisi, 0);
    });

    test('boş indeks: bos=true', () {
      final m = NehirOkumaModeli.olustur(
        indeks: const NehirIndeks(),
        gun: bugun,
        simdi: bugun,
      );
      expect(m.bos, isTrue);
      expect(m.simdiDk, isNotNull);
    });

    test('§6 beş durum etiketi tek tabloda (Planlanan/Algılandı/Onaylı/'
        'Gerçekleşen/Cihazdan)', () {
      expect(
        [
          NehirDurum.planlanan,
          NehirDurum.algilandi,
          NehirDurum.onayli,
          NehirDurum.gerceklesen,
          NehirDurum.cihazdan,
        ].map(_tr.durumEtiketi).toSet().length,
        5,
      );
    });
  });

  group('NehirEksen (saatli + Gün içi çizimi)', () {
    testWidgets('Geçmiş → Şimdi → Gün içi → Gün sonu → Gelecek sırası', (
      t,
    ) async {
      final simdi = DateTime(2026, 11, 9, 11, 42);
      final m = NehirOkumaModeli.olustur(
        indeks: NehirIndeks(
          ekSatirlar: {
            nehirGunAnahtari(simdi): [_saatli('Koşu', 8, 10)],
          },
          adaylar: [
            onayliAday(CandidateKind.appointment, 'Diş', DateTime(2026, 11, 9)),
          ],
        ),
        gun: simdi,
        simdi: simdi,
      );
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: NehirEksen(
                model: m,
                strings: _tr,
                gunSonu: const Text('GUNSONU-ICERIK'),
                satirKarti: (r) => Text('SATIR:${r.baslik}'),
              ),
            ),
          ),
        ),
      );
      double y(Finder f) => t.getTopLeft(f).dy;
      final gecmis = y(find.text('SATIR:Koşu'));
      final simdiY = y(find.byKey(const ValueKey('nehir-simdi')));
      final gunici = y(find.text(_tr.groupUntimed));
      final gunsonu = y(find.byKey(const ValueKey('nehir-eksen-gunsonu')));
      final gelecek = y(find.byKey(const ValueKey('nehir-gelecek')));
      expect(gecmis < simdiY, isTrue);
      expect(simdiY < gunici, isTrue);
      expect(gunici < gunsonu, isTrue);
      expect(gunsonu < gelecek, isTrue);
      expect(find.text('08:10'), findsOneWidget);
      expect(find.text('Şimdi 11:42'), findsOneWidget);
    });

    // L2-194: at 200 % text the hour column grows, the hour stays one line.
    testWidgets('2.0x: saat sütunu büyür, saat tek satır kalır', (t) async {
      final simdi = DateTime(2026, 11, 9, 11, 42);
      final m = NehirOkumaModeli.olustur(
        indeks: NehirIndeks(
          ekSatirlar: {
            nehirGunAnahtari(simdi): [_saatli('Koşu', 8, 10)],
          },
        ),
        gun: simdi,
        simdi: simdi,
      );
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: NehirEksen(
                  model: m,
                  strings: _tr,
                  gunSonu: const SizedBox(),
                  satirKarti: (r) => Text('SATIR:${r.baslik}'),
                ),
              ),
            ),
          ),
        ),
      );
      final saat = find.text('08:10');
      final satir = find.text('SATIR:Koşu');
      final tekSatir = t.getSize(saat).height;
      final harf = t.getSize(satir).height;
      expect(tekSatir, lessThanOrEqualTo(harf * 1.5), reason: 'one line');
      expect(t.getSize(saat).width, greaterThan(48));
      expect(t.takeException(), isNull);
    });
  });

  group('W1/W11 ekran', () {
    testWidgets('W1: bugün, onaylı adaylar Gün içi + Gün sonu + Gelecek', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        adaylar: [
          onayliAday(CandidateKind.appointment, 'Diş randevusu', _gun(0)),
          onayliAday(CandidateKind.appointment, 'Fatura', _gun(1)),
        ],
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      expect(find.byKey(const ValueKey('nehir-eksen')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-simdi')), findsOneWidget);
      expect(find.text(_tr.groupUntimed), findsOneWidget);
      expect(find.text('Diş randevusu'), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-eksen-gecmis')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-gun-sonu')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-gelecek')), findsOneWidget);
      expect(find.text(_c.tomorrowRows(1)), findsOneWidget);
      // Ön tablo C: DaySummaryCard/HydrationCard nehirde çizilmez.
      expect(find.text('DaySummaryCard'), findsNothing);
    });

    testWidgets('W11: boş gün — eksen, Şimdi ve Gün sonu var; örnek cümle '
        'Anlat/Sor girdisine yazılır, göndermez', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      expect(find.byKey(const ValueKey('nehir-bos-gun')), findsOneWidget);
      expect(find.text(_c.emptyPlan), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-simdi')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-gun-sonu')), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('nehir-ornek-0')));
      await t.tap(find.byKey(const ValueKey('nehir-ornek-0')));
      await t.pumpAndSettle();
      final alan = t.widget<TextField>(
        find.byKey(const ValueKey('nehir-girdi')),
      );
      expect(alan.controller!.text, _c.examples[0]);
      expect(kapsayici(t).read(nehirBekleyenProvider), isEmpty);
    });

    testWidgets('Gün sonu: bugün günlük yazılır; kayıt bugüne gider', (
      t,
    ) async {
      final o = bellekOrtami();
      final yazilan = <JournalEntry>[];
      await pumpNehir(
        t,
        o,
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk(yazilan)),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-gunluk-girdi')));
      await t.enterText(
        find.byKey(const ValueKey('nehir-gunluk-girdi')),
        'Güzel gün\nayrıntı',
      );
      await t.tap(find.byKey(const ValueKey('nehir-gunluk-kaydet')));
      await t.pumpAndSettle();
      expect(yazilan.length, 1);
      expect(yazilan.single.title, 'Güzel gün');
      expect(DateUtils.isSameDay(yazilan.single.date, DateTime.now()), isTrue);
    });

    testWidgets('Gün sonu: yazma başarısızsa metin kutuda kalır', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        ekOverride: [
          journalProvider.overrideWith(
            (ref) => _SahteGunluk([], basari: false),
          ),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-gunluk-girdi')));
      await t.enterText(
        find.byKey(const ValueKey('nehir-gunluk-girdi')),
        'tek nüsha',
      );
      await t.tap(find.byKey(const ValueKey('nehir-gunluk-kaydet')));
      await t.pumpAndSettle();
      final alan = t.widget<TextField>(
        find.byKey(const ValueKey('nehir-gunluk-girdi')),
      );
      expect(alan.controller!.text, 'tek nüsha');
    });

    testWidgets('Gün sonu: geçmiş günde günlük SALT-OKUNUR, yazma yok', (
      t,
    ) async {
      final o = bellekOrtami();
      final yazilan = <JournalEntry>[];
      await pumpNehir(
        t,
        o,
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk(yazilan)),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
      await t.pumpAndSettle();
      await t.ensureVisible(
        find.byKey(const ValueKey('nehir-gunluk-salt-okunur')),
      );
      expect(
        find.byKey(const ValueKey('nehir-gunluk-salt-okunur')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nehir-gunluk-girdi')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-gunluk-kaydet')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-simdi')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-gelecek')), findsNothing);
      expect(yazilan, isEmpty);
    });

    testWidgets('Daha fazla: AI günlük/Z-raporu yalnız AI varsa', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-arsiv')));
      expect(find.byKey(const ValueKey('nehir-arsiv')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-programlar')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-ai-gunluk')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-z-raporu')), findsNothing);

      final o2 = bellekOrtami();
      await pumpNehir(
        t,
        o2,
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => true),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-z-raporu')));
      expect(find.byKey(const ValueKey('nehir-ai-gunluk')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-z-raporu')), findsOneWidget);
    });

    testWidgets('Gün sonu satırı erişilebilirlik tap eylemiyle çalışır', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        ekRotalar: ['/today/mood'],
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-ruh-hali')));
      await t.pumpAndSettle();
      t.semantics.tap(find.semantics.byLabel('Ruh hâli'));
      await t.pumpAndSettle();
      expect(find.text('HEDEF:/today/mood'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Ruh hâli düğmesi mevcut rotaya gider', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        ekRotalar: ['/today/mood'],
        ekOverride: [
          journalProvider.overrideWith((ref) => _SahteGunluk([])),
          aiAvailableProvider.overrideWith((ref) async => false),
        ],
      );
      await t.ensureVisible(find.byKey(const ValueKey('nehir-ruh-hali')));
      await t.tap(find.byKey(const ValueKey('nehir-ruh-hali')));
      await t.pumpAndSettle();
      expect(find.text('HEDEF:/today/mood'), findsOneWidget);
    });
  });

  group('Manuel giriş ikincil katman (+ Hızlı kayıt)', () {
    testWidgets(
      '+ sayfası 7 çip; çip mevcut rotaya gider; ana ekranda çip yok',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(
          t,
          o,
          ekRotalar: ['/finance/quick-entry'],
          ekOverride: [
            journalProvider.overrideWith((ref) => _SahteGunluk([])),
            aiAvailableProvider.overrideWith((ref) async => false),
          ],
        );
        expect(find.byKey(const ValueKey('nehir-hizli-islem')), findsNothing);
        await t.tap(find.byKey(const ValueKey('nehir-hizli')));
        await t.pumpAndSettle();
        for (final id in [
          'kilo',
          'ogun',
          'islem',
          'pomodoro',
          'ruh',
          'km',
          'yasam',
        ]) {
          expect(find.byKey(ValueKey('nehir-hizli-$id')), findsOneWidget);
        }
        await t.tap(find.byKey(const ValueKey('nehir-hizli-islem')));
        await t.pumpAndSettle();
        expect(find.text('HEDEF:/finance/quick-entry'), findsOneWidget);
      },
    );
  });
}
