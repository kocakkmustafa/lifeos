// L2-058 — a weekday said in the past is the last such day; the card shows it
// before anything is saved. A weekday that can mean the future is asked.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

/// A Monday.
final _now = DateTime(2026, 12, 14, 12);

CaptureDay _day(String lang, String text) =>
    captureDayOf(text, now: _now, languageCode: lang, dayFirst: lang != 'en');

void main() {
  group('the last such day is filled in', () {
    for (final (lang, text, day) in [
      ('tr', 'salı günü 300 lira harcadım', 8),
      ('tr', 'Cuma günü 45 dk koştum', 11),
      ('tr', 'pazar günü markete 850 TL verdim', 13),
      ('tr', 'geçen salı 300 TL fatura ödedim', 8),
      ('tr', 'geçen pazartesi 20 dk yürüdüm', 7),
      ('en', r'spent $40 on groceries on Friday', 11),
      ('en', 'ran 30 minutes last Tuesday', 8),
      ('en', 'Last Monday I swam 40 minutes', 7),
      ('de', 'Am Freitag habe ich 45 € ausgegeben', 11),
      ('de', 'letzten Montag 30 Minuten gelaufen', 7),
      ('es', 'el viernes gasté 45 €', 11),
      ('es', 'el martes pasado corrí 30 minutos', 8),
      ('pt', 'na sexta-feira gastei 45 €', 11),
      ('fr', "vendredi j'ai payé 45 €", 11),
      ('fr', 'mardi dernier 45 € au marché', 8),
      ('it', 'venerdì ho speso 45 €', 11),
      ('id', 'jumat lalu belanja 45 €', 11),
      ('pl', 'w piątek wydałem 45 zł', 11),
      ('hi', 'शुक्रवार को 450 ₹ खर्च किया', 11),
      ('ar', 'يوم الجمعة دفعت 45 €', 11),
      ('ja', '金曜日に4500円使った', 11),
      ('zh', '星期五花了45元', 11),
      ('ko', '금요일에 45000원 썼어요', 11),
      // Turkish and English words are read in every language.
      ('de', 'on Friday I paid 45 €', 11),
      ('de', 'Am Freitag habe ich 40 Euro bezahlt', 11),
      ('it', 'venerdì ho pagato 45 €', 11),
      ('it', 'sabato abbiamo speso 30 €', 12),
      ('it', 'venerdì ho fatto la spesa, 45 €', 11),
      ('it', 'venerdì ho preso un taxi, 20 €', 11),
      ('fr', "samedi j'ai mangé au resto, 30 €", 12),
      ('fr', "vendredi j'ai pris un taxi, 20 €", 11),
      ('fr', "vendredi j'ai déjà payé 45 €", 11),
      ('fr', 'samedi je suis allé au cinéma, 12 €', 12),
      ('de', 'Am Freitag habe ich im Restaurant gegessen, 45 €', 11),
      ('fr', 'samedi je suis allée au cinéma, 12 €', 12),
      ('fr', 'samedi nous sommes allés au cinéma, 24 €', 12),
      ('it', 'sabato ho corso tutta la mattina', 12),
      ('de', 'Freitag bin ich 5 km gelaufen', 11),
      ('de', 'Am Freitag haben wir 40 € bezahlt', 11),
      ('fr', "vendredi j'ai acheté du pain, 3 €", 11),
      ('fr', 'samedi on a mangé au resto, 40 €', 12),
      ('it', 'sabato abbiamo mangiato fuori, 60 €', 12),
      ('tr', 'cumartesi giyecek 500 TL aldım', 12),
      ('en', 'Friday I got to the gym and ran 30 minutes', 11),
      ('en', 'hit 14k steps on Saturday', 12),
      ('tr', 'salı günü markette içecek 45 TL aldım', 8),
      ('en', 'spent 40 dollars on Sunday', 13),
    ]) {
      test('[$lang] $text', () {
        final d = _day(lang, text);
        expect((d.date, d.open), (DateTime(2026, 12, day), false));
        expect(d.past, isTrue);
        expect(d.elsewhere, isTrue, reason: 'the card must name the day');
      });
    }
  });

  group('still asked', () {
    for (final (lang, text) in [
      ('tr', 'salı günü 300 lira'),
      ('tr', 'Cuma bileti 200 TL'),
      ('tr', 'cuma günü 5000 adım'),
      ('tr', 'pazartesi günü 20 dk koştum'),
      ('tr', 'salı günü 300 lira ödeyeceğim'),
      ('tr', 'geçen hafta salı 300 lira harcadım'),
      ('tr', 'cumaya kadar 300 lira harcadım'),
      ('tr', 'salı ve perşembe 30 dk koştum'),
      ('tr', 'her cuma 30 dk koştum'),
      ('en', r'Friday lunch $12'),
      ('en', r'paid $40 for the Friday tickets, will go'),
      ('en', r'I need to pay $40 on Friday'),
      ('en', 'ran every Friday 30 minutes'),
      ('en', 'bought it on Black Friday for 40 dollars'),
      ('en', 'ran 30 minutes this Friday'),
      ('en', 'last week on Tuesday I ran 30 minutes'),
      ('en', 'ran 30 minutes on Monday'),
      ('de', 'Am Freitag 45 € für Karten'),
      ('es', 'el viernes voy a gastar 45 €'),
      ('fr', 'vendredi 45 €'),
      ('id', 'jumat belanja 45 €'),
      ('ja', '来週の金曜日に4500円'),
      ('zh', '上周五花了45元'),
      ('ko', '금요일에 45000원'),
      // Review of the final head: no past, or the week before last.
      ('tr', 'salı günü 300 lira ödeyecektim'),
      ('tr', 'salı günü 300 lira ödeseydim'),
      ('de', 'Vorletzten Freitag habe ich 40 Euro bezahlt'),
      ('de', 'Am Freitag habe ich Zahnarzt, 80 Euro'),
      ('es', 'gasté 40 € el viernes antepasado'),
      ('pl', 'w przedzeszły piątek wydałem 40 zł'),
      ('fr', "vendredi avant-dernier j'ai payé 40 €"),
      ('it', 'Venerdì ho appuntamento 50 euro'),
      ('ja', '金曜日に3000円使いたい'),
      // Second review of the fixes.
      ('it', 'il penultimo venerdì ho speso 40 €'),
      ('es', 'el penúltimo viernes gasté 40 €'),
      ('de', 'Vorvergangenen Freitag habe ich 40 € bezahlt'),
      ('ko', '지지난 금요일에 45000원 썼어요'),
      ('ja', '先々週の金曜日に3000円使った'),
      ('ar', 'الجمعة قبل الماضي دفعت 40 دولار'),
      ('it', 'Sabato ho partita di calcetto, 10 euro'),
      ('it', 'venerdì ho visita, 50 euro'),
      ('tr', 'salı günü 300 lira ödemeliydim'),
      ('tr', 'cuma 200 lira harcayabilirdim'),
      ('ja', '金曜日に3000円使ったら'),
      ('en', "I've got to pay \$40 on Friday"),
      ('de', 'Am Freitag hätte ich 40 Euro bezahlt'),
      // "have" + a noun is a plan, not a past form.
      ('it', 'Sabato ho calcetto, 10 euro'),
      ('it', 'Lunedì ho corso di inglese, 20 euro'),
      ('it', 'Venerdì ho concerto, 30 euro'),
      ('de', 'Am Samstag habe ich Gesangsunterricht, 30 Euro'),
      ('de', 'Am Freitag habe ich Geschäftsessen, 40 Euro'),
      ('de', 'Am Freitag habe ich Bericht, 20 Euro'),
      ('fr', "Samedi j'ai foot, 10 €"),
      ('fr', "Samedi j'ai tennis, 15 €"),
      ('fr', "vendredi j'ai rendez-vous chez le dentiste, 50 €"),
      ('fr', 'samedi je suis au bureau, 12 € de parking'),
      ('es', 'El sábado tengo partido, 10 €'),
      ('pt', 'Sábado tenho jogo, 10 €'),
      ('hi', 'पिछले से पिछले शुक्रवार को 450 ₹ खर्च किया'),
      ('fr', "Samedi j'ai une séance de kiné, 50 €"),
      ('fr', "vendredi j'ai le dentiste, 50 €"),
      ('fr', "vendredi j'ai piscine, 5 €"),
      ('en', r'Got to attend a $40 class on Friday'),
      ('de', 'Am Freitag Mittagessen, 15 €'),
      ('de', 'Am Freitag Augenarzt, 80 €'),
      ('fr', "Samedi j'ai kiné, 50 €"),
      ('fr', "Samedi j'ai karaté, 15 €"),
      ('de', 'Am Freitag bin ich eingeladen, 20 € Geschenk'),
      ('de', 'Am Freitag ist das Studio geschlossen, 10 €'),
      ('de', 'Am Freitag ist Betriebsfest, 15 €'),
      ('de', 'Am Freitag Kino, ich bin erkältet, 12 €'),
      ('it', 'venerdì ho corso per principianti, 30 €'),
      ('de', 'Am Samstag bin ich gebucht, 300 € Gage'),
      ('de', 'Am Samstag ist das Hotel gebucht, 120 €'),
      ('de', 'Am Freitag ist der Tisch bestellt, 40 €'),
      ('de', 'Am Freitag habe ich Zahnarzt, ist aber schon bezahlt, 80 €'),
      ('it', 'Lunedì ho corso 2 ore, 20 €'),
    ]) {
      test('[$lang] $text', () {
        final d = _day(lang, text);
        expect((d.date, d.open), (null, true));
      });
    }
  });

  test('Indonesian "cuma" is "only": no Friday is filled in', () {
    final d = _day('id', 'Cuma beli kado buat adik 50 ribu');
    expect(d.date, isNull);
    expect(d.past, isFalse);
    // Not a weekday at all: nothing is asked.
    expect((d.open, d.mentioned), (false, false));
  });

  test('a past form with "けど" and a leg day are read', () {
    expect(_day('ja', '金曜日に3000円使ったけど').date, DateTime(2026, 12, 11));
    expect(
      _day('tr', 'Cuma bacak antrenmanı yaptım 1 saat').date,
      DateTime(2026, 12, 11),
    );
  });

  test('a date next to its weekday stays the date', () {
    final d = _day('en', r'spent $40 on Tuesday, December 8');
    expect(d.date, DateTime(2026, 12, 8));
  });
}
