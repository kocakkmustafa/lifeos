// L2-053 — the router decides question, plan, record, change and negation
// per part and per language, before any part becomes a record.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/routing/message_router.dart';

const r = MessageRoute.record;
const q = MessageRoute.question;
const p = MessageRoute.plan;
const c = MessageRoute.change;
const n = MessageRoute.negation;

void expectRoutes(String text, List<MessageRoute> want, {String app = 'tr'}) {
  final m = routeMessage(text, appLanguage: app);
  expect(m.routes, want, reason: '$text -> ${m.parts}');
}

void main() {
  group('mixed message gives both results', () {
    test('record then question (tr)', () {
      final m = routeMessage(
        'dün 300 lira harcadım, bu ay ne kadar oldu?',
        appLanguage: 'tr',
      );
      expect(m.routes, [r, q]);
      expect(m.recordText, 'dün 300 lira harcadım');
      expect(m.questionText, 'bu ay ne kadar oldu?');
    });
    test('record then question in one sentence (en)', () {
      expectRoutes('spent 40 on lunch. how much this week?', [r, q], app: 'en');
    });
    test('record then plan', () {
      expectRoutes('2 kahve içtim ve daha içmeyeceğim', [r, p]);
      expectRoutes('drank 2 coffees but will not drink more', [
        r,
        p,
      ], app: 'en');
    });
    test('negation then record', () {
      expectRoutes('su içmedim ama 3 kahve içtim', [n, r]);
    });
    test('a record only: the parser gets the message unchanged', () {
      final m = routeMessage('dün, 300 TL market', appLanguage: 'tr');
      expect(m.onlyRecords, isTrue);
      expect(m.recordText, 'dün, 300 TL market');
    });
  });

  group('a question never writes', () {
    for (final (lang, text) in [
      ('tr', 'bu ay ne kadar harcadım'),
      ('tr', 'bugün su içtim mi'),
      ('en', 'how much did I spend this month'),
      ('de', 'Wie viel habe ich diese Woche ausgegeben'),
      ('es', '¿Cuánto gasté este mes?'),
      ('es', 'cuanto gaste hoy'),
      ('fr', 'combien j ai dépensé ce mois'),
      ('it', 'quanto ho speso oggi'),
      ('pt', 'quanto gastei hoje'),
      ('pl', 'ile wydałem w tym tygodniu'),
      ('id', 'berapa pengeluaran saya bulan ini'),
      ('ar', 'كم صرفت هذا الشهر'),
      ('hi', 'इस महीने मैंने कितना खर्च किया'),
      ('ja', '今月いくら使った'),
      ('ko', '이번 달 얼마 썼어'),
      ('zh', '这个月花了多少钱'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [q], app: lang));
    }
  });

  group('a plan never becomes a spent amount', () {
    for (final (lang, text) in [
      ('tr', 'yarın 100 dolar göndereceğim'),
      ('en', "I'll pay 50 for rent tomorrow"),
      ('de', 'ich werde morgen 30 euro zahlen'),
      ('es', 'mañana voy a pagar 200 pesos'),
      ('fr', 'je vais payer 40 euros demain'),
      ('it', 'domani pagherò 30 euro'),
      ('pt', 'vou gastar 50 reais amanhã'),
      ('pl', 'jutro zapłacę 50 zł, chcę oszczędzać'),
      ('id', 'besok saya akan bayar 50 ribu'),
      ('ar', 'سأدفع 50 دولار غدا'),
      ('hi', 'कल मैं 500 रुपये दूंगा'),
      ('ja', '明日2000円払う予定'),
      ('ko', '내일 만원 쓸 거예요'),
      ('zh', '明天要花100块'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [p], app: lang));
    }
  });

  group('a negation never saves', () {
    for (final (lang, text) in [
      ('tr', 'bugün kahve içmedim'),
      ('en', "didn't drink any coffee today"),
      ('de', 'heute keinen Kaffee getrunken'),
      ('es', 'hoy no tomé café'),
      ('fr', "je n'ai pas bu de café"),
      ('it', 'oggi non ho bevuto caffè'),
      ('pt', 'não bebi café hoje'),
      ('pl', 'nie piłem dzisiaj kawy'),
      ('id', 'hari ini saya tidak minum kopi'),
      ('ar', 'لم أشرب القهوة اليوم'),
      ('hi', 'आज मैंने कॉफी नहीं पी'),
      ('ja', '今日はコーヒーを飲まなかった'),
      ('ko', '오늘 커피 안 마셨어'),
      ('zh', '今天没喝咖啡'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [n], app: lang));
    }
  });

  // L2-080: "make yesterday's coffee 3 euros" was offered as a NEW expense.
  group('an order to set a record to a number is a change', () {
    for (final (lang, text) in [
      ('en', "make yesterday's coffee 3 euros"),
      ('en', 'make my lunch 12.50'),
      ('en', "make yesterday's coffee €3"),
      ('en', 'make the water 500 ml'),
      ('de', 'mach den Kaffee von gestern 3 Euro'),
      ('es', 'pon el café de ayer en 3 euros'),
      ('fr', 'mets le café d’hier à 3 euros'),
      ('it', 'metti l’acqua di oggi a 500 ml'),
      ('pt', 'coloca o café de ontem em 3 euros'),
      ('pl', 'ustaw wczorajszą kawę na 3 euro'),
      ('id', 'jadikan kopi kemarin 30 ribu'),
      ('ar', 'اجعل قهوة امس 3 يورو'),
      ('ja', '昨日のコーヒーを3ユーロにして'),
      ('ko', '어제 커피를 3유로로 해줘'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [c], app: lang));
    }
    for (final (lang, text) in [
      ('en', 'made the coffee 3 euros'),
      ('en', 'make the bed'),
      ('en', 'make the payment of 300 euros'),
      ('es', 'puse 3 euros en la hucha'),
      ('it', 'ho messo 300 euro da parte'),
      ('ja', '昨日コーヒーを3杯飲んだ'),
    ]) {
      test('[$lang] no change: $text', () {
        expectRoutes(text, [r], app: lang);
      });
    }
  });

  group('a change is a change, not a new record', () {
    for (final (lang, text) in [
      ('tr', "dünkü 300'ü 350 yap"),
      ('tr', 'son kahveyi sil'),
      ('tr', '300 değil 350 olacaktı'),
      ('en', "change yesterday's lunch to 45"),
      ('en', 'delete the last coffee'),
      ('de', 'lösche den letzten Kaffee'),
      ('es', 'cambia el almuerzo de ayer a 45'),
      ('fr', 'supprime le dernier café'),
      ('it', 'cancella l ultimo caffè'),
      ('pt', 'apaga o último café'),
      ('pl', 'usuń ostatnią kawę'),
      ('id', 'hapus kopi terakhir'),
      ('ar', 'احذف القهوة الأخيرة'),
      ('hi', 'आखिरी कॉफी हटा दो'),
      ('ja', '最後のコーヒーを削除して'),
      ('ko', '마지막 커피 삭제해줘'),
      ('zh', '把昨天的午饭改成45'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [c], app: lang));
    }
  });

  group('records stay records', () {
    for (final (lang, text) in [
      ('tr', 'markete 300 TL harcadım'),
      ('tr', '2 bardak su içtim'),
      ('tr', 'yemek 250 tl'),
      ('en', 'spent 40 on lunch'),
      ('de', 'habe 5 Euro für Kaffee bezahlt'),
      ('es', 'gasté 30 euros en el almuerzo'),
      ('fr', "j'ai dépensé 20 euros"),
      ('it', 'ho speso 30 euro per il pranzo'),
      ('pt', 'gastei 50 reais no mercado'),
      ('pl', 'wydałem 50 zł na zakupy'),
      ('id', 'saya bayar 50 ribu untuk makan siang'),
      ('ar', 'دفعت 50 دولار على الغداء'),
      ('hi', 'मैंने 500 रुपये खर्च किए'),
      ('ja', 'ランチに1000円使った'),
      ('ko', '점심에 만원 썼어'),
      ('zh', '午饭花了50块'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [r], app: lang));
    }
  });

  group('a negated feeling is a mood record, not "did not happen"', () {
    for (final (lang, text) in [
      ('tr', 'ruh halim iyi değil'),
      ('tr', 'moralim hiç iyi değil'),
      ('en', 'mood not good'),
      ('en', "I don't feel well"),
      ('de', 'meine Stimmung ist nicht gut'),
      ('es', 'no me siento bien'),
      ('fr', 'je ne me sens pas bien'),
      ('it', 'non mi sento bene'),
      ('pt', 'não me sinto bem'),
      ('ja', '気分が良くない'),
      ('ko', '기분이 안 좋아'),
      ('zh', '心情不好'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [r], app: lang));
    }
    test('without a feeling word the negation still stops', () {
      expectRoutes('bugün su içmedim', [n]);
      expectRoutes("I didn't drink coffee today", [n], app: 'en');
    });
  });

  group('nouns that look like rule words stay records (L2-058 sets)', () {
    for (final (lang, text) in [
      ('tr', 'kıymalı pide 220 TL'),
      ('tr', 'elmalı turta 90 TL'),
      ('tr', 'bağırsak ilacı 150 TL'),
      ('tr', 'dirsek kremi 120 TL'),
      ('tr', '10 dk ip atladım'),
      ('tr', 'lastikleri değiştirttim 6.800 TL'),
      ('en', 'Target \$45'),
      ('en', 'Got to the airport by taxi for \$40'),
      ('en', 'received 500 euros from my editor'),
      ('en', 'oil change 54.99 dollars'),
    ]) {
      test('[$lang] $text', () => expectRoutes(text, [r], app: lang));
    }
    test('the rule words themselves still decide', () {
      expectRoutes('spor yapmalıyım', [p]);
      expectRoutes('para kalırsa ayakkabı alacağım', [p]);
      expectRoutes('kahvaltıyı atladım', [n]);
      expectRoutes('dünkü kahveyi değiştir', [c]);
      expectRoutes("I've got to pay rent", [p], app: 'en');
      expectRoutes('my target is 10000 steps', [p], app: 'en');
      expectRoutes('change the lunch to 45', [c], app: 'en');
      expectRoutes('edit the last entry', [c], app: 'en');
    });
    test('an unpaid bill stays a record', () {
      expectRoutes('Electricity bill not paid yet \$50', [r], app: 'en');
    });
  });

  test('a decimal comma is no joint', () {
    final m = routeMessage('hemoglobin 13,5 değil', appLanguage: 'tr');
    expect(m.parts.single.text, 'hemoglobin 13,5 değil');
    expect(m.routes, [n]);
    expectRoutes('su 1,5 litre içtim', [r]);
  });

  test('a named record set to a number is a change (tr)', () {
    expectRoutes('hedefi 15 yap', [c]);
    expectRoutes('kahveyi 2 yap', [c]);
    expectRoutes('kahveyi 2 yapar mısın', [c]);
  });

  test('what was done, or will be, is no order to change (tr)', () {
    expectRoutes('Yürüyüşü 30 dakika yaptım', [r]);
    expectRoutes('Antrenmanı 1 saat yaptım', [r]);
    expectRoutes('Koşuyu 5 km yaptım', [r]);
    expectRoutes('Yarın koşuyu 5 km yapacağım', [p]);
  });

  test('a polite order is still an order, a told habit is none', () {
    for (final (lang, text) in [
      ('en', 'make the coffee 3 euros please'),
      ('en', "can you make yesterday's coffee 3 euros?"),
      ('de', 'mach den Kaffee 3 Euro bitte'),
      ('es', 'pon el café a 3 euros por favor'),
    ]) {
      expectRoutes(text, [c], app: lang);
    }
    for (final (lang, text) in [
      ('en', 'I make the bed 3 times'),
      ('de', 'Ich mache den Haushalt 2 Stunden'),
    ]) {
      expectRoutes(text, [r], app: lang);
    }
  });

  group('each language by its own rules', () {
    test('"Mi salario 1200 €" on a Turkish phone is a Spanish record', () {
      final m = routeMessage('Mi salario 1200 €', appLanguage: 'tr');
      expect(m.routes, [r]);
      expect(m.recordLanguage, 'es');
    });
    test('the Italian "mi" is no question either', () {
      expectRoutes('Mi è costato 30 euro il pranzo', [r]);
    });
    test('the Turkish question word still asks on a Spanish phone', () {
      final m = routeMessage('kahve içtim mi', appLanguage: 'es');
      expect(m.routes, [q]);
    });
    test('Portuguese "no" is "in the", not a negation', () {
      final m = routeMessage('gastei 30 reais no mercado', appLanguage: 'es');
      expect(m.routes, [r]);
      expect(m.recordLanguage, 'pt');
    });
    test('a Turkish sentence without Turkish letters stays Turkish', () {
      final m = routeMessage('market 300', appLanguage: 'tr');
      expect(m.recordLanguage, 'tr');
    });
  });

  group('repair round: joints and words the first set showed weak', () {
    test('Arabic: the comma "،" and an attached "و" before a question', () {
      expectRoutes('اشتريت قهوة ب ٢٠ ريال، وبكرة ناوي اشتري كتاب', [
        r,
        p,
      ], app: 'ar');
      expectRoutes('شربت ٣ كاسات مويه اليوم وكم شربت امس؟', [r, q], app: 'ar');
    });
    test('Arabic: a word that merely starts with "و" is no record', () {
      expectRoutes('لم آكل وجبة الغداء', [n], app: 'ar');
    });
    test('Arabic: a plan word with an attached pronoun', () {
      expectRoutes('هدفي ١٠٠٠٠ خطوة', [p], app: 'ar');
      expectRoutes('ميزانيتي للمطاعم ٥٠٠', [p], app: 'ar');
    });
    test('Korean: a finished past form or "-고" ends a part', () {
      expectRoutes('점심 8000원 썼어 이번 주 합계 얼마야?', [r, q], app: 'ko');
      expectRoutes('맥주는 안 마시고 물 두 잔 마셨어', [n, r], app: 'ko');
    });
    test('Korean: a wish, an "instead of" and a trailing sign stay whole', () {
      expectRoutes('커피 마시고 싶어', [p], app: 'ko');
      expectRoutes('커피 5000원 말고 4500원으로 해줘', [c], app: 'ko');
      expectRoutes('오늘 산책 못 했어 ㅠㅠ', [n], app: 'ko');
    });
    test('Hindi: one amount set to another is a change', () {
      expectRoutes('चाय ५० नहीं ४० कर दो', [c], app: 'hi');
    });
    test('Hinglish is judged as Hindi, also on a Turkish phone', () {
      expectRoutes('aaj wali chai delete kar do', [c], app: 'hi');
      expectRoutes('aaj wali chai delete kar do', [c], app: 'tr');
      expectRoutes('maine aaj coffee nahi piya', [n], app: 'tr');
    });
    test('"not <number>" after a change belongs to the change', () {
      expectRoutes('change the taxi to 30, not 40', [c], app: 'en');
    });
    test("someone else's purchase is no record of the user", () {
      expectRoutes('my brother paid 300 for the tickets', [p], app: 'en');
      expectRoutes('my wife and I spent 200 on dinner', [r], app: 'en');
      expectRoutes('I bought my sister a gift for 50', [r], app: 'en');
    });
  });

  group('a day that closes a record sentence stays with the record', () {
    test('before a question', () {
      final m = routeMessage(
        '300 lira harcadım, dün. Bu ay ne kadar oldu?',
        appLanguage: 'tr',
      );
      expect(m.routes, [r, q]);
      expect(m.recordText, contains('dün'));
    });
    test('before a plan', () {
      final m = routeMessage(
        'kahveye 50 lira harcadım, dün; yarın 100 lira harcayacağım',
        appLanguage: 'tr',
      );
      expect(m.routes, [r, p]);
      expect(m.recordText, contains('dün'));
    });
    test('a day that opens the next sentence still goes with it', () {
      final m = routeMessage(
        'kahve içtim. dün, ne kadar harcadım?',
        appLanguage: 'tr',
      );
      expect(m.recordText, isNot(contains('dün')));
    });
  });

  group('review of the repair round: words that only look like a rule', () {
    test('someone paying the user is the user\'s income', () {
      expectRoutes('my boss paid me 3000 today', [r], app: 'en');
      expectRoutes('they paid me back 50', [r], app: 'en');
      expectRoutes('my friend José bought a laptop for 900', [p], app: 'en');
    });
    test('a price someone asks is no purchase', () {
      expectRoutes('mechanic wanted \$700 for the brakes', [p], app: 'en');
      expectRoutes('ev için 900 bin TL isteniyor', [p]);
    });
    test('Hindi "X nahi Y" with a unit word or a rupee sign is a change', () {
      expectRoutes('लंच 280 रुपये नहीं 250 रुपये था', [c], app: 'hi');
      expectRoutes('₹280 नहीं ₹250 था', [c], app: 'hi');
    });
    test('Hinglish negation on an English phone', () {
      expectRoutes('coffee nahi piya', [n], app: 'en');
    });
    test('Korean massage, Chinese membership and Arabic year are records', () {
      expectRoutes('안마 받았어 60000원', [r], app: 'ko');
      expectRoutes('交了会员费200元', [r], app: 'zh');
      expectRoutes('聚会花了300', [r], app: 'zh');
      expectRoutes('دفعت اشتراك سنة ٣٠٠', [r], app: 'ar');
      expectRoutes('اشتراك سنوي ١٢٠', [r], app: 'ar');
    });
    test('the Arabic and Chinese future still plans', () {
      expectRoutes('سأشتري حذاء غدا', [p], app: 'ar');
      expectRoutes('我会买新手机', [p], app: 'zh');
    });
    test('a Turkish leg and drink are no plan', () {
      expectRoutes('bacağım ağrıyor', [r]);
      expectRoutes('içeceğe 30 TL verdim', [r]);
      expectRoutes('yarın market alışverişi yapacağım', [p]);
    });
    test('a past "changed" is a record unless it says to what', () {
      expectRoutes('changed my tyres, 400', [r], app: 'en');
      expectRoutes('changed the lunch to 250', [c], app: 'en');
      expectRoutes('cambié el aceite 50€', [r], app: 'es');
      expectRoutes('cambié el almuerzo a 30', [c], app: 'es');
      expectRoutes('is my lunch total correct?', [q], app: 'en');
    });
    test('a zero product is no negation', () {
      expectRoutes('drank a coke zero', [r], app: 'en');
      expectRoutes('tomei uma coca zero', [r], app: 'pt');
      expectRoutes('sıfır şeker kola içtim', [r]);
      expectRoutes('zero coffee today', [n], app: 'en');
    });
    test('Korean past forms 줬어, 탔어 end a part', () {
      expectRoutes('엄마한테 용돈 50000원 줬어 다음 달에도 줄 거야', [r, p], app: 'ko');
    });
  });

  group('second review: holes the first fixes opened or left', () {
    test('Turkish first person future still plans', () {
      expectRoutes('bu akşam pizza yiyeceğim, 300 TL', [p]);
      expectRoutes('2 kahve içeceğim', [p]);
      expectRoutes('500 kalori yakacağım', [p]);
    });
    test('a past "changed" with a price or a payee is a record', () {
      expectRoutes('cambié las pastillas de freno por 80 euros', [
        r,
      ], app: 'es');
      expectRoutes('changed the brake pads, paid 300 to the mechanic', [
        r,
      ], app: 'en');
      expectRoutes("j'ai changé les pneus 400€", [r], app: 'fr');
      expectRoutes('ho cambiato le gomme 400 euro', [r], app: 'it');
      expectRoutes('zmieniłem opony 400 zł', [r], app: 'pl');
      expectRoutes('ganti oli 50 ribu', [r], app: 'id');
    });
    test('a change with a target number still changes', () {
      expectRoutes("j'ai changé le déjeuner en 30", [c], app: 'fr');
      expectRoutes('ho cambiato il pranzo a 30', [c], app: 'it');
      expectRoutes('zmieniłem obiad na 30', [c], app: 'pl');
      expectRoutes('ganti makan siang jadi 30 ribu', [c], app: 'id');
    });
    test("someone else's gift to the user is theirs, not the user's", () {
      expectRoutes('my wife bought me a gift for 50', [p], app: 'en');
      expectRoutes('my mom ordered us pizza 40', [p], app: 'en');
    });
    test('a single Turkish price asked is no purchase', () {
      expectRoutes('ev sahibi 20 bin TL istiyor', [p]);
      expectRoutes('tamirci 700 lira istedi', [p]);
      expectRoutes('kahve istedim, 40 TL ödedim', [r]);
    });
    test('Chinese concert, fee and mahjong; Arabic sandwich and snack', () {
      expectRoutes('演唱会门票800元', [r], app: 'zh');
      expectRoutes('交了会费200', [r], app: 'zh');
      expectRoutes('打麻将输了200', [r], app: 'zh');
      expectRoutes('سندويش ٢٠ ريال', [r], app: 'ar');
      expectRoutes('سناك ١٥', [r], app: 'ar');
    });
    test('zero products in Japanese, Turkish and English', () {
      expectRoutes('コカ・コーラ ゼロ 150円', [r], app: 'ja');
      expectRoutes('sıfır km araba aldım 900 bin', [r]);
      expectRoutes('zero-alcohol beer 5', [r], app: 'en');
      expectRoutes('monster zero 3\$', [r], app: 'en');
    });
    test('Korean massage clinic', () {
      expectRoutes('안마시술 6만원', [r], app: 'ko');
      expectRoutes('커피 안 마셨어', [n], app: 'ko');
    });
    test('a day between a record and a question belongs to the record', () {
      for (final t in [
        '300 lira harcadım, dün, bu ay ne kadar oldu?',
        '300 lira harcadım, dün ama bu ay ne kadar oldu?',
      ]) {
        final m = routeMessage(t, appLanguage: 'tr');
        expect(m.routes, [r, q], reason: '$t ${m.parts}');
        expect(m.recordText, contains('dün'), reason: t);
      }
    });
    test('a bare amount after a plan or a negation is theirs', () {
      expectRoutes('Yarın markete gideceğim, 300 lira.', [p]);
      expectRoutes('need to buy new tires, 600 dollars', [p], app: 'en');
      expectRoutes('Kahve almadım, 50 lira', [n]);
      expectRoutes('Markete gittim, 300 lira tuttu.', [r]);
    });
  });

  group('third review: records the rule words still cost', () {
    test('an asked price that was paid is the record', () {
      expectRoutes('Usta 700 lira istedi, ödedim', [r]);
      expectRoutes('mechanic wanted \$700, I paid it', [r], app: 'en');
      expectRoutes('tamirci 700 lira istedi', [p]);
    });
    test('sandwich, nearly, clubs and sugar-free are records', () {
      expectRoutes('اكلت سندويتش ب 20 ريال', [r], app: 'ar');
      expectRoutes('花了将近500块', [r], app: 'zh');
      expectRoutes('去会所花了800元', [r], app: 'zh');
      expectRoutes('糖質ゼロのビール買った 300円', [r], app: 'ja');
      expectRoutes('kaçak çay aldım 200 TL', [r]);
    });
    test('a service someone else did is a record', () {
      expectRoutes('me cambiaron el aceite 50€', [r], app: 'es');
      expectRoutes('cambio de aceite 50€', [r], app: 'es');
      expectRoutes("j'ai fait changer les pneus 400€", [r], app: 'fr');
      expectRoutes('ho fatto cambiare le gomme 400 euro', [r], app: 'it');
    });
    test('two unit words are still a bare amount', () {
      expectRoutes('Yarın markete gideceğim, 5 bin lira', [p]);
      expectRoutes('besok mau belanja, 50 ribu rupiah', [p], app: 'id');
    });
  });

  group('the day of a record said in another part', () {
    test('a negation before the record carries the day to it', () {
      final m = routeMessage(
        'Dün kahve içmedim ama çay aldım 20 lira.',
        appLanguage: 'tr',
      );
      expect(m.routes, [n, r]);
      expect(m.recordText, startsWith('Dün'));
    });
    test('a day in another sentence does not', () {
      final m = routeMessage(
        'Dün ne kadar harcadım? Çay aldım 20 lira.',
        appLanguage: 'tr',
      );
      expect(m.recordText, isNot(contains('Dün')));
    });
    String? rec(String text, [String app = 'tr']) =>
        routeMessage(text, appLanguage: app).recordText;
    test('a day asked in a question of the sentence does not', () {
      expect(
        rec('Dün ne kadar harcadım, çay aldım 20 lira'),
        isNot(contains('Dün')),
      );
      expect(
        rec('Cuma ne kadar harcadım, kahve aldım 30 lira'),
        isNot(contains('Cuma')),
      );
    });
    test('a day of a plan does not (it would become a past day)', () {
      expect(
        rec('Cuma günü doktora gideceğim, kahve aldım 50 lira'),
        isNot(contains('Cuma')),
      );
      expect(
        rec("Ayın 28'inde tatile çıkacağım, kahve aldım 50 lira"),
        isNot(contains('28')),
      );
    });
    test('a day of a change does not', () {
      expect(
        rec('Dünkü kahveyi düzelt 40 olsun, çay aldım 20 lira'),
        isNot(contains('Dünkü')),
      );
    });
    test('a negation that denies the day itself does not', () {
      expect(rec('Dün değil, 50 lira ödedim'), isNot(contains('Dün')));
      expect(
        rec('Not yesterday, I paid 50 dollars', 'en'),
        isNot(contains('yesterday')),
      );
      for (final t in [
        'Hayır dün değil, 50 lira ödedim',
        'Dün değil ki, 50 lira ödedim',
      ]) {
        expect(rec(t), isNot(contains('ün')), reason: t);
      }
      for (final t in [
        'No, not yesterday, I paid 50 dollars',
        "It wasn't yesterday, I paid 50 dollars",
      ]) {
        expect(rec(t, 'en'), isNot(contains('yesterday')), reason: t);
      }
    });
    test('a one-word negation of the day carries it', () {
      expect(rec('Dün içmedim ama çay aldım 20 lira'), startsWith('Dün'));
      expect(
        rec('Ayer no tomé café pero compré té por 2 euros', 'es'),
        startsWith('Ayer'),
      );
    });
    test('a German nicht after the day negates the verb, not the day', () {
      expect(
        rec(
          'Gestern nicht ins Kino gegangen, aber Popcorn gekauft 5 Euro',
          'de',
        ),
        startsWith('Gestern'),
      );
    });
    test('a day alone before a plan is not given to the record', () {
      expect(
        rec('Kahve aldım 30 lira. Pazartesi. Doktora gideceğim.'),
        isNot(contains('Pazartesi')),
      );
    });
    test('a negation in another sentence does not', () {
      expect(
        rec('Dün kahve içmedim. Çay aldım 20 lira.'),
        isNot(contains('Dün')),
      );
    });
    test('a day alone between a record and a question is the record\'s', () {
      final m = routeMessage(
        '300 lira harcadım. Dün. Bu ay ne kadar oldu?',
        appLanguage: 'tr',
      );
      expect(m.recordText, 'Dün 300 lira harcadım.');
    });
    test('that day never goes on to a record after the question', () {
      final m = routeMessage(
        'Kahve aldım 30 lira. Dün. Bu ay ne kadar? Çay aldım 20 lira.',
        appLanguage: 'tr',
      );
      expect(m.recordText, 'Dün Kahve aldım 30 lira.; Çay aldım 20 lira.');
    });
  });
}
