// L2-058 — a number read only in part never becomes an amount on the card.
// When digits, a smaller unit, a fraction word, a second number, a price per
// piece or a discount beside the value is left over, the app asks. For every
// kind of record.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

final _now = DateTime(2026, 12, 14, 12);

/// The amounts on the cards of [text]; an open one is null.
List<Object?> _shown(String lang, String text) => [
  for (final i in proposeStory(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: _now,
      appLanguage: lang,
      profileCurrency: lang == 'tr' ? 'TRY' : 'EUR',
    ),
    allListedKinds(),
    now: _now,
  ))
    for (final f in i.proposal.fields)
      if (f.spec is MoneySpec || f.spec is QuantitySpec) f.value,
];

void main() {
  group('read to its end', () {
    for (final (lang, text, want) in const [
      ('en', 'coffee 3 euros 50', Money(350, 'EUR')),
      ('en', 'coffee 3 euros 50 cents', Money(350, 'EUR')),
      ('en', 'coffee 3 euros and 50 cents', Money(350, 'EUR')),
      ('en', 'coffee 3€50', Money(350, 'EUR')),
      ('en', 'coffee two euros 50', Money(250, 'EUR')),
      ('en', "rent 1'250 euros", Money(125000, 'EUR')),
      ('en', 'taxi 12 pounds twenty', Money(1220, 'GBP')),
      ('tr', 'kahve 60 lira 50 kuruş', Money(6050, 'TRY')),
      ('tr', 'kahve 60 buçuk lira', Money(6050, 'TRY')),
      ('tr', 'taksi 125 lira elli kuruş', Money(12550, 'TRY')),
      ('de', 'Kaffee 3 Euro 50', Money(350, 'EUR')),
      ('fr', 'café 3 euros 50', Money(350, 'EUR')),
      ('en', 'slept 7h30', Quantity(7.5, 'h')),
      ('en', 'walked 8 thousand 500 steps', Quantity(8500, 'steps')),
      ('tr', '2 buçuk litre su içtim', Quantity(2500, 'ml')),
      ('tr', 'kilom 72,5 kg', Quantity(72.5, 'kg')),
    ]) {
      test('[$lang] $text', () => expect(_shown(lang, text), contains(want)));
    }

    test('both numbers of a blood pressure', () {
      expect(_shown('tr', 'tansiyon 135 85'), [
        const Quantity(135, 'mmHg'),
        const Quantity(85, 'mmHg'),
      ]);
    });
  });

  group('the number that was meant', () {
    for (final (lang, text, want) in const [
      ('en', r'a quarter of a million dollars landed', Money(25000000, 'USD')),
      ('tr', 'telefona iki buçuk bin lira verdim', Money(250000, 'TRY')),
      ('en', 'three quarters of an hour of pilates', Quantity(45, 'min')),
      ('en', 'a quarter of an hour of yoga', Quantity(15, 'min')),
      ('tr', 'üç çeyrek saat yüzdüm', Quantity(45, 'min')),
      ('en', 'an hour of yoga', Quantity(60, 'min')),
      ('tr', 'yirmi beş dakika yoga yaptım', Quantity(25, 'min')),
      ('en', 'hiked for three hours', Quantity(180, 'min')),
      ('en', 'boxing class, 55 minutes, arms are dead', Quantity(55, 'min')),
      ('en', r'Rent paid today, $1,850', Money(185000, 'USD')),
      ('en', 'passport renewal fee, 130 USD', Money(13000, 'USD')),
    ]) {
      test('[$lang] $text', () => expect(_shown(lang, text), [want]));
    }

    test('an amount behind the comma keeps the day before it', () {
      final items = proposeStory(
        StoryInput(
          inputId: 'i',
          text: r'Rent paid yesterday, $1,850',
          ownerRef: 'guest',
          writtenAt: _now,
          appLanguage: 'en',
          profileCurrency: 'USD',
        ),
        allListedKinds(),
        now: _now,
      );
      final p = items.single.proposal;
      expect(p.field('amount')?.value, const Money(185000, 'USD'));
      expect(p.field('day')?.value, '2026-12-13');
    });

    test('an amount of the next sentence is not the subscription\'s', () {
      expect(_shown('en', 'Netflix renewed. 15 dollars for lunch'), [
        const Money(1500, 'USD'),
      ]);
    });

    test(
      'a payment that comes back is asked where no subscription is read',
      () {
        expect(
          _shown('en', 'Gym 40 euros a month, not cheap'),
          isNot(contains(const Money(4000, 'EUR'))),
        );
      },
    );

    test('a run stays a run beside a glass of water', () {
      expect(_shown('tr', 'sabah 45 dakika koştum sonra 2 bardak su içtim'), [
        const Quantity(45, 'min'),
        const Quantity(500, 'ml'),
      ]);
    });
  });

  group('asked: corrected, planned, only seen or said in part', () {
    for (final (lang, text, wrong) in const [
      ('en', r'spent $30, no wait, $36 at the pharmacy', Money(3000, 'USD')),
      ('en', r'spent $30, hang on, $36', Money(3000, 'USD')),
      ('tr', 'markete 300 lira, yok dur, 350 lira verdim', Money(30000, 'TRY')),
      ('en', r'salary came in, $3 400', Money(300, 'USD')),
      ('en', r'lunch was $1 200', Money(100, 'USD')),
      (
        'en',
        'planned 60 minutes of cycling, quit after 40',
        Quantity(60, 'min'),
      ),
      ('en', 'just shy of 8000 steps', Quantity(8000, 'steps')),
      (
        'tr',
        'yemek 400 lira tuttu üstüne bahşiş de bıraktım',
        Money(40000, 'TRY'),
      ),
      ('en', r'saw a couch for $900, way too expensive', Money(90000, 'USD')),
      ('tr', 'bir koltuk gördüm 9000 lira', Money(900000, 'TRY')),
      ('en', '155.6 pounds before breakfast', Money(15560, 'GBP')),
      ('en', 'scale says 142 pounds', Money(14200, 'GBP')),
    ]) {
      test('[$lang] $text', () {
        expect(_shown(lang, text), isNot(contains(wrong)));
      });
    }
  });

  group('no amount on the card while something is left over', () {
    for (final (lang, text) in const [
      // Money.
      ('en', 'coffee between 3 and 4 euros'),
      ('en', 'coffee between 3 dollars and four'),
      ('en', 'coffee 3 euros or 4 euros'),
      ('en', 'coffee 5 euros, 1 euro discount'),
      ('en', 'dinner 60 euros, my half was 30'),
      ('en', '3 beers at 4 euros'),
      ('en', 'coffee 3 euros-ish'),
      ('en', 'coffee 3 dollars higher'),
      ('en', 'lunch 10/12 euros'),
      ('tr', '3 bira 120 şer lira'),
      ('tr', '5 ekmek 10 liradan aldım'),
      ('tr', 'kahve iki kere 60 dolar'),
      ('tr', 'maaş 45 bin küsur'),
      ('tr', 'kahve 60 70 lira tuttu'),
      ('de', 'Kaffee zwischen 3 und 4 Euro'),
      ('es', 'café 3 euros con 50'),
      ('it', 'caffè 1 euro e 20'),
      ('fr', 'loyer 1 250 euros'),
      ('pl', 'kawa 12 zł 50 gr'),
      // Subscription and budget.
      ('en', 'my Netflix subscription is 12 dollars 99 a month'),
      ('en', 'Spotify 9 euros 99 per month'),
      // Sport.
      ('en', 'ran for 1h30'),
      ('en', 'ran 5 km 300'),
      ('tr', '1.30 saat koştum'),
      ('de', '2,5 Stunden gelaufen'),
      // Weight.
      ('tr', 'kilom 72 buçuk kg'),
      ('tr', 'kilom 72 virgül 5'),
      ('tr', 'kilom 72.500 kg'),
      ('en', 'weighed 72 or 73 kg'),
      ('en', 'weighed 160 and a half lbs'),
      // Water, sleep, pulse, study.
      ('en', 'drank 2 to 3 liters of water'),
      ('en', 'slept 6 or 7 hours'),
      ('tr', '7.30 saat uyudum'),
      ('en', 'pulse 72 to 75'),
      ('en', 'studied 2 hours 15'),
    ]) {
      test(
        '[$lang] $text',
        () => expect(_shown(lang, text).whereType<Object>(), isEmpty),
      );
    }
  });

  group('a doubt in the words is asked', () {
    for (final (lang, text) in const [
      ('en', 'tea, 3 mugs so far'),
      ('en', 'finished my second coffee, so 2 cups today'),
      ('tr', 'çay, 3 bardak oldu'),
      ('en', r'the shop paid out $87.30'),
      ('en', 'the neighbour walks 12000 steps a day'),
      ('tr', 'Komşunun oğlu günde 15 bin adım atıyor'),
    ]) {
      test(
        '[$lang] $text',
        () => expect(_shown(lang, text).whereType<Object>(), isEmpty),
      );
    }
  });

  group('something beside the value changes it: asked', () {
    for (final (lang, text) in const [
      ('en', 'had 2 coffees, sorry 3'),
      ('en', 'had 2 coffees, no 3'),
      ('en', 'drank 2 liters of water, sorry 1.5'),
      ('en', 'walked 8000 steps, sorry 9000'),
      ('en', 'slept 7 hours, actually it was 6'),
      ('en', 'slept 8 hours, no wait 7'),
      ('tr', '30 dakika koştum, pardon 40'),
      ('en', 'weight 72 kg, sorry 73'),
      ('en', 'weight 72 kg, no 73 kg'),
      ('en', 'pulse 72, sorry 82'),
      ('en', 'worked out 1 hour, no 45 minutes'),
      ('en', 'gas 45 dollars, make it 54'),
      ('en', 'gas 45 dollars, well 54 with the wash'),
      ('tr', 'markete 200 lira verdim, 250 lira olacak'),
      ('en', 'gas 45 dollars. Sorry, 54 dollars'),
      ('es', 'gasolina 45 euros, perdón 54'),
      ('pl', 'benzyna 45 zł, nie 54 zł'),
      ('en', 'slept 2 hours less than usual'),
      ('tr', 'normalden 2 saat az uyudum'),
      ('tr', '2 saat az uyudum'),
      ('tr', '2 saat geç uyudum'),
      ('en', 'had 2 coffees less than yesterday'),
      ('en', 'walked 2000 more steps than yesterday'),
      ('en', 'worked out 20 minutes less than usual, 40 minutes'),
      ('en', 'waist 2 cm smaller'),
      ('tr', 'dünden 2000 adım fazla attım'),
      ('en', 'two tickets 25 dollars a ticket'),
      ('en', 'dinner 20 dollars a head for 3'),
      ('en', 'parking 3 dollars an hour, 4 hours'),
      ('en', 'got paid 20 dollars an hour for 5 hours'),
      ('en', 'hotel 150 dollars a night, 3 nights'),
      ('tr', 'otele gecelik 2000 lira 3 gece'),
      ('en', 'spent 5 dollars on coffee every day for 4 days'),
      ('tr', 'günde 100 lira harcadım 5 gün'),
      ('tr', 'yemek kişi başı 300 lira, 3 kişi'),
      ('tr', '3 ekmek aldım, biri 15 lira'),
      ('tr', 'benzin litre 45 lira 40 litre'),
      ('tr', 'sinema bileti 200 lira iki tane aldım'),
      ('tr', 'sinema bileti 200 lira, iki tane'),
      ('en', 'yoga 30 minutes twice today'),
      ('tr', '30 dakika yoga, iki kez'),
      ('en', 'drank three 500 ml bottles of water'),
      ('en', 'walked 30 minutes to work and 30 minutes back'),
      ('tr', 'spor 2 kere 30 dakika'),
      ('en', 'walked 30 minutes each way'),
      ('en', 'studied 25 minutes x 4'),
      ('tr', '25 dakika x 4 ders çalıştım'),
      ('en', 'ate two 300 kcal sandwiches'),
      ('en', 'ate 300 kcal per slice pizza, 3 slices'),
      ('tr', '2 porsiyon 300 kalorilik makarna yedim'),
      ('en', 'ate 2 bars of 150 kcal'),
      ('de', '4 Bier je 5 Euro'),
      ('fr', '3 cafés à 4 euros'),
      ('es', '3 cafés a 4 euros'),
      ('es', '3 cafés 4 euros cada uno'),
      ('pl', '3 kawy po 12 zł'),
      ('en', 'half of a 60 dollar dinner'),
      ('en', 'paid half of the 60 dollar bill'),
      ('en', 'rent 1500 dollars, my roommate pays half'),
      ('en', 'pizza 30 dollars between the two of us'),
      ('en', 'pizza 30 dollars, Tom gave me 10 back'),
      ('en', 'dentist 1200 dollars, insurance covered 900'),
      ('en', 'dentist 200 dollars, insurance covers 80%'),
      ('tr', 'yemek 900 lira tuttu, üçe böldük'),
      ('tr', 'yemek 900 lira, Ali 400 verdi'),
      ('tr', 'Netflix aboneliğim ayda 230 lira, 4 kişi bölüşüyoruz'),
      ('tr', 'yemek 900 lira, 3 kişi bölüştük'),
      ('en', 'my Spotify subscription is 11 dollars a month, I pay half'),
      ('en', 'ate half of a 800 calorie pizza'),
      ('tr', '800 kalorilik pizzanın yarısını yedim'),
      ('de', 'Pizza 60 Euro, zu dritt geteilt'),
      ('fr', 'pizza 60 euros, partagé en trois'),
      ('en', 'shoes 120 dollars marked down to 80'),
      ('en', 'jeans 80 dollars, half price'),
      ('tr', 'ayakkabı 1200 lira, yarı fiyatına'),
      ('tr', 'ayakkabı 1200 lira, sepette %20'),
      ('en', 'groceries 80 dollars, used a 20 dollar coupon'),
      ('en', 'groceries 85 dollars, got 15 refunded'),
      ('tr', 'market 450 lira, 50 lirası puandan düştü'),
      ('tr', 'market 450 lira, 50 lira puan kullandım'),
      ('tr', "700 liralık alışveriş yaptım, 500'ü hediye çeki"),
      ('tr', '200 lira verdim, 35 lira geri aldım'),
      ('tr', 'kasiyere 200 lira verdim, para üstü 35 lira'),
      ('en', 'paid with a 50 dollar bill, coffee was 5'),
      ('tr', 'kazak 300 lira, sonra iade ettim'),
      ('en', 'bought shoes 80 dollars, returned them'),
      ('en', 'dinner 60 dollars, 10 of it was on a gift card'),
      ('de', 'Schuhe 80 Euro, 10 Euro Rabatt'),
      ('tr', 'taksi 180 lira, bahşişle 200'),
      ('tr', 'taksi 180 lira tuttu 200 verdim'),
      ('tr', 'taksi 180 lira, üstü kalsın dedim 200 verdim'),
      ('tr', 'ayakkabı 1200 lira, üstüne 300 daha verdim'),
      ('tr', 'berber 250 lira, 50 fazladan verdim'),
      ('tr', 'kitap 300 lira + kargo'),
      ('tr', 'elbise 800 lira KDV hariç'),
      ('en', 'dinner 40 dollars excluding tax'),
      ('en', 'bike 400 dollars, paid 50 now'),
      ('en', 'bike 400 dollars, 50 down'),
      ('tr', 'telefon 30.000 lira, 5.000 peşin verdim'),
      ('en', 'salary 3000 dollars gross, 2200 net'),
      ('en', 'taxi 20 dollars and tipped 5'),
      ('en', 'my Spotify subscription is 11 dollars a month plus tax'),
      ('en', 'spent 20, 25 dollars on lunch'),
      ('tr', 'çay 20 tost 80 lira'),
      ('tr', '100 dolar harcadım, 4200 lira yapıyor'),
      ('tr', 'gece 5 saat, öğlen 1 saat uyudum'),
      ('tr', 'akşam yemeğinde 700 kalori, tatlı 150 kalori yedim'),
      ('tr', '1 saat 20 spor yaptım'),
      ('en', 'gym for an hour and 15'),
      ('tr', '8 saat uyudum, 1 saati uyanık geçti'),
      ('en', 'drank 750ml water, spilled 200'),
      ('en', 'had 3 coffees, last one half'),
      ('tr', '2 kahve içtim, yarısını döktüm'),
      ('en', 'studied 3 hours, 1 hour was youtube'),
      ('en', 'weight 72 kg with clothes on, minus 1'),
      ('en', 'nearly 20 dollars on lunch'),
      ('tr', 'markete neredeyse 200 lira verdim'),
      ('tr', '200 liraya yakın market'),
      ('en', 'walked over 10000 steps'),
      ('en', 'worked out almost an hour'),
      ('en', 'weight almost 72 kg'),
    ]) {
      test(
        '[$lang] $text',
        () => expect(_shown(lang, text).whereType<Object>(), isEmpty),
      );
    }
  });

  group('a clear amount stays', () {
    for (final (lang, text, want) in const [
      ('tr', 'kahveye ikiyüz elli lira verdim', Money(25000, 'TRY')),
      ('tr', 'kira onbeş bin lira', Money(1500000, 'TRY')),
      ('tr', 'sekizbin beş yüz adım attım', Quantity(8500, 'steps')),
      ('en', 'an hour of boxing, paid 20 dollars for it', Money(2000, 'USD')),
      ('en', 'an hour of boxing, paid 20 dollars for it', Quantity(60, 'min')),
      ('en', 'oil change 54 dollars', Money(5400, 'USD')),
      ('tr', 'benim payım 780 lira ödedim', Money(78000, 'TRY')),
      ('tr', 'halı saha kişi başı 180 lira, ödedim', Money(18000, 'TRY')),
      ('en', '2 coffees 8 euros', Money(800, 'EUR')),
      ('en', 'Etsy paid out 87 euros to me', Money(8700, 'EUR')),
      ('en', 'rent paid 900 euros', Money(90000, 'EUR')),
      ('en', 'drank 2 litres of water', Quantity(2000, 'ml')),
      ('tr', 'günde 2 kahve içiyorum', Quantity(2, 'count')),
      ('tr', 'kira 1.250,50 TL', Money(125050, 'TRY')),
      ('tr', '1,5 saat koştum', Quantity(90, 'min')),
    ]) {
      test('[$lang] $text', () => expect(_shown(lang, text), contains(want)));
    }
  });
}
