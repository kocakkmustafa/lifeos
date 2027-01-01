// L2-058 — somebody else paid a rent, an invoice or the like: never a sure
// expense, whatever else the sentence says. One's own payment stays one.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';

import '../../support/amount_measurement.dart';

typedef _Got = ({List<String> records, List<String> asked});

const _readers = {
  'quick entry': amountsOfQuickEntry,
  'story card': amountsOnCard,
};

// Sentences that were a sure expense.
const _asked = {
  'es': [
    'el inquilino pagó el alquiler de mayo 500 euros',
    'la inquilina pagó la renta de mayo 500 euros',
    'mi inquilino pagó el alquiler de este mes 500 euros',
    'inquilino pagó alquiler 500 euros',
    'ayer pagó el inquilino el alquiler en Madrid 500 euros',
    'el inquilino, Juan, pagó el alquiler 500 euros',
  ],
  'fr': [
    'le locataire a payé le loyer de mai 500 euros',
    'le loyer de mai, le locataire a payé 500 euros le loyer',
  ],
  'it': [
    "l'inquilino ha pagato l'affitto di maggio 500 euro",
    'inquilino ha pagato affitto 500 euro',
  ],
  'de': [
    'Der Mieter hat die Miete für Mai überwiesen 500 Euro',
    'Der Mieter hat die Miete gestern überwiesen 500 Euro',
    'Mieter überwies Miete 500 Euro',
    'Der Mieter zahlte die Miete 500 Euro',
    'Der Mieter überweist die Miete 500 Euro',
  ],
  'pt': [
    'o inquilino pagou o aluguel 500 euros',
    'o inquilino pagou o aluguel de maio 500 euros',
  ],
  'en': [
    'my client, Maria, sent the rent for May 400 dollars',
    'my client, maria, sent the rent 400 dollars',
    'my tenant called, sent the rent for May 400 dollars',
    'my client, Maria, sent the rent for May four hundred dollars',
  ],
};

// One's own payment, also to that person: as before.
const _own = {
  'es': [
    'pagué el alquiler de mayo 500 euros',
    'ayer pagué el alquiler en Madrid 500 euros',
    'pago el alquiler 500 euros',
    'pagué al inquilino la fianza 500 euros',
    'se pagó el alquiler 500 euros',
    'pagué la factura del cliente 500 euros',
  ],
  'fr': [
    "j'ai payé le loyer de mai 500 euros",
    'nous avons payé le loyer 500 euros',
    'on a payé le loyer 500 euros',
    "j'ai versé la caution au locataire 500 euros",
  ],
  'it': [
    "ho pagato l'affitto di maggio 500 euro",
    "abbiamo pagato l'affitto 500 euro",
    "ho pagato la cauzione all'inquilino 500 euro",
  ],
  'de': [
    'Ich habe die Miete für Mai überwiesen 500 Euro',
    'Wir haben die Miete bezahlt 500 Euro',
    'Miete für Mai überwiesen 500 Euro',
    'Kaffee mit Kunde, Rechnung bezahlt 500 Euro',
    'Dem Mieter die Kaution überwiesen 500 Euro',
    'Ich zahlte dem Kunden die Rechnung 500 Euro',
  ],
  'pt': [
    'paguei o aluguel de maio 500 euros',
    'a gente pagou o aluguel 500 euros',
    'paguei a caução ao inquilino 500 euros',
  ],
  'en': [
    'paid the rent for May 400 dollars',
    'I paid the invoice for my client 400 dollars',
    'saw my client, sent the rent 400 dollars',
    'after a call with the new client, paid the invoice 90 dollars',
    'dinner with two clients, paid the bill 130 dollars',
    'visited my tenant and paid the bill 45 dollars',
    'took a client to lunch, paid the bill 80 dollars',
    'after the client dinner, paid the bill 90 dollars',
  ],
  'tr': [
    'mayıs kirasını ödedim 500 lira',
    'kiracıya depozitoyu ödedim 500 lira',
  ],
  'pl': ['zapłaciłem czynsz za maj 500 PLN'],
  'id': ['saya membayar sewa bulan Mei 500 USD'],
};

/// Subjects, verbs with what was paid, and what else may be said.
typedef _Parts = ({
  List<String> who,
  List<String> paid,
  List<String> also,
  List<String> sum,
});

const Map<String, _Parts> _made = {
  'en': (
    who: ['my tenant, Bob,', 'the client, a nice guy,', 'my client called,'],
    paid: ['sent the rent', 'paid the invoice', 'wired the deposit'],
    also: ['', 'for May', 'on Monday', 'from Berlin'],
    sum: ['400 dollars', r'$1,400'],
  ),
  'es': (
    who: ['el inquilino', 'mi clienta', 'Marta', 'los inquilinos'],
    paid: ['pagó el alquiler', 'ha transferido la renta', 'pagaron la factura'],
    also: ['', 'de mayo', 'ayer', 'en Madrid'],
    sum: ['500 euros', '€500'],
  ),
  'fr': (
    who: ['le locataire', 'ma cliente', 'Marie'],
    paid: ['a payé le loyer', 'a enfin viré le loyer', 'a réglé la facture'],
    also: ['', 'de mai', 'hier', 'à Paris'],
    sum: ['500 euros', '500 €'],
  ),
  'it': (
    who: ["l'inquilino", 'la mia cliente', 'Marta'],
    paid: [
      "ha pagato l'affitto",
      'ha già versato il canone',
      'pagò la fattura',
    ],
    also: ['', 'di maggio', 'ieri', 'a Roma'],
    sum: ['500 euro', '500 €'],
  ),
  'de': (
    who: ['Der Mieter', 'Meine Kundin', 'Mieter'],
    paid: [
      'hat die Miete überwiesen',
      'überwies die Miete',
      'zahlt die Rechnung',
      'bezahlte die Kaution',
    ],
    also: ['', 'für Mai', 'gestern', 'in Berlin'],
    sum: ['500 Euro', '500 €'],
  ),
  'pt': (
    who: ['o inquilino', 'minha cliente', 'Marta'],
    paid: ['pagou o aluguel', 'transferiu o aluguer', 'pagou a fatura'],
    also: ['', 'de maio', 'ontem', 'em Lisboa'],
    sum: ['500 euros', '500 €'],
  ),
  'tr': (
    who: ['kiracım', 'müşterim', 'Ahmet'],
    paid: ['kirayı ödedi', 'faturayı yatırdı', 'kirayı gönderdi'],
    also: ['', 'mayıs için', 'dün', "Ankara'dan"],
    sum: ['500 lira', '₺500'],
  ),
  'pl': (
    who: ['najemca', 'klientka', 'Marta'],
    paid: ['zapłacił czynsz', 'przelała czynsz', 'opłaciła fakturę'],
    also: ['', 'za maj', 'wczoraj', 'w Krakowie'],
    sum: ['500 PLN', '500 EUR'],
  ),
  'id': (
    who: ['penyewa', 'klien saya', 'pelanggan'],
    paid: ['membayar sewa', 'sudah transfer sewa', 'melunasi tagihan'],
    also: ['', 'bulan Mei', 'kemarin', 'di Bali'],
    sum: ['500 USD', '500 EUR'],
  ),
  'ja': (
    who: ['入居者が', 'お客様から'],
    paid: ['家賃を払った', '請求書の分を振り込んだ'],
    also: ['', '5月分', '昨日'],
    sum: ['¥5000', '500 EUR'],
  ),
  'ko': (
    who: ['세입자가', '고객이'],
    paid: ['월세를 냈다', '청구서를 입금했다'],
    also: ['', '5월분', '어제'],
    sum: ['500 USD', '500 EUR'],
  ),
  'zh': (
    who: ['租客', '客户'],
    paid: ['付了房租', '转了账单的钱'],
    also: ['', '五月的', '昨天'],
    sum: ['500 USD', '500 EUR'],
  ),
  'hi': (
    who: ['किरायेदार ने', 'ग्राहक ने'],
    paid: ['किराया दिया', 'बिल चुकाया'],
    also: ['', 'मई का', 'कल'],
    sum: ['500 USD', '500 EUR'],
  ),
  'ar': (
    who: ['المستأجر', 'العميل'],
    paid: ['دفع الإيجار', 'سدد الفاتورة'],
    also: ['', 'لشهر مايو', 'أمس'],
    sum: ['500 USD', '500 EUR'],
  ),
};

Iterable<String> _sentences(_Parts p) sync* {
  for (final who in p.who) {
    for (final paid in p.paid) {
      for (final also in p.also) {
        for (final sum in p.sum) {
          for (final order in [
            [who, paid, also, sum],
            [also, who, paid, sum],
            [who, paid, sum, also],
          ]) {
            yield order.where((w) => w.isNotEmpty).join(' ');
          }
        }
      }
    }
  }
}

bool _expense(_Got r) => r.records.any((s) => s.startsWith('expense'));

void main() {
  for (final MapEntry(key: name, value: read) in _readers.entries) {
    group('$name:', () {
      for (final MapEntry(key: lang, value: texts) in _asked.entries) {
        for (final text in texts) {
          test('[$lang] asked: $text', () {
            final got = read(text, lang);
            expect(got.records, isEmpty);
            expect(got.asked, isNotEmpty);
          });
        }
      }

      for (final MapEntry(key: lang, value: texts) in _own.entries) {
        for (final text in texts) {
          test("[$lang] one's own: $text", () {
            final got = read(text, lang);
            final before = captureReadWhole('', () => read(text, lang));
            expect(got.records, before.records);
            expect(got.asked, before.asked);
            expect(_expense(got), isTrue);
          });
        }
      }

      for (final MapEntry(key: lang, value: parts) in _made.entries) {
        test('[$lang] who, verb, thing, month or day, order', () {
          for (final text in {..._sentences(parts)}) {
            final got = read(text, lang);
            final before = captureReadWhole('', () => read(text, lang));
            expect(_expense(got), isFalse, reason: text);
            if (_expense(before)) {
              expect(got.asked, isNotEmpty, reason: text);
            } else {
              expect(got.records, before.records, reason: text);
              expect(got.asked, before.asked, reason: text);
            }
          }
        });
      }

      test('a record beside it stays', () {
        for (final (lang, text) in [
          (
            'es',
            'el inquilino pagó el alquiler de mayo 500 euros, café 3 euros',
          ),
          ('de', 'Der Mieter zahlte die Miete 500 Euro, Kaffee 3 Euro'),
          ('en', 'my client called, sent the rent 400 dollars, lunch 3 euros'),
        ]) {
          expect(read(text, lang).records, contains('expense 3 EUR'));
        }
      });
    });
  }
}
