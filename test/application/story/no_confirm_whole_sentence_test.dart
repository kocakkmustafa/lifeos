// L2-055 — with asking off a sentence saves itself only when every word of it
// is explained: clear expenses in every language of the app, crossed with what
// a person may add to them. One word more, and it asks. Invented data; the
// sentences were not read by native speakers.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/story/clear_expense.dart';

import '../../support/amount_measurement.dart' show describeAmount;
import 'no_confirm_quick_entry_test.dart' show savedDays;
import '../../support/capture_base_measurement.dart' show baseNow;

typedef _Language = ({
  String currency,

  /// Saved without asking.
  List<String> clear,

  /// Said beside a clear expense, before or after it, with or without a comma.
  Map<String, List<String>> beside,

  /// Whole sentences.
  List<String> other,
});

const Map<String, _Language> _languages = {
  'en': (
    currency: 'USD',
    clear: [
      'spent 25 dollars on a taxi',
      'I paid 25 dollars for lunch today',
      'yesterday I spent 25 dollars on coffee',
      'bought coffee for 25 dollars',
      r'I spent $25 at the supermarket.',
    ],
    beside: {
      'not saved': ["don't save this", 'do not save it', 'just kidding'],
      'delete': ['delete this', 'delete the last one'],
      'ask': ['ask me first'],
      'again': ['every day', 'again', 'twice', 'each week'],
      'plan': ['tomorrow', 'next week', 'I will'],
      'unreal': ['if I could', 'I wish', 'almost', 'not', 'in my dream'],
      'words of others': ['he said', 'my friend wrote', 'for example'],
      'clause': ['and my friend paid it back', 'and 10 dollars on tea'],
    },
    other: [
      'I would have spent 25 dollars on a taxi',
      'I spend 25 dollars on coffee',
      'she spent 25 dollars on coffee',
      'we spent 25 dollars on coffee',
      'I never spent 25 dollars on coffee',
      'I spent about 25 dollars on coffee',
      'I spent 25 dollars on nothing',
    ],
  ),
  'tr': (
    currency: 'TRY',
    clear: [
      'kahveye 250 TL harcadım',
      'bugün kahveye 250 TL harcadım',
      'dün taksiye 90 lira verdim',
      'öğle yemeği için 300 TL ödedim',
      '250 liraya kahve aldım',
    ],
    beside: {
      'not saved': ['kaydetme', 'bunu kaydetme', 'şaka yaptım'],
      'delete': ['sil', 'bunu sil', 'sonuncuyu sil'],
      'ask': ['önce bana sor', 'önce sor'],
      'again': ['her gün', 'yine', 'iki kez', 'her hafta', 'hep'],
      'plan': ['yarın', 'haftaya', 'harcayacağım'],
      'unreal': ['keşke', 'sanki', 'neredeyse', 'değil', 'rüyamda'],
      'words of others': ['dedi', 'arkadaşım yazdı', 'mesela'],
      'clause': ['arkadaşım geri verdi', 'çaya da 20 TL verdim'],
    },
    other: [
      'kahveye 250 TL harcadım mı',
      'kahveye 250 TL harcasaydım',
      'kahveye 250 TL harcıyorum',
      'kahveye 250 TL harcamadım',
      'kahveye 250 TL harcadı',
      'kahveye 250 TL harcadık',
      'kahveye yaklaşık 250 TL harcadım',
      'her gün kahveye 250 TL harcadım',
    ],
  ),
  'de': (
    currency: 'EUR',
    clear: [
      'ich habe 25 Euro für ein Taxi ausgegeben',
      'heute 25 Euro für Kaffee ausgegeben',
      'gestern habe ich 25 Euro für das Mittagessen bezahlt',
      'ich habe heute 25 € für Lebensmittel ausgegeben',
    ],
    beside: {
      'not saved': ['nicht speichern', 'speichere das nicht'],
      'delete': ['lösche das', 'löschen'],
      'ask': ['frag mich zuerst'],
      'again': ['jeden Tag', 'wieder', 'zweimal'],
      'plan': ['morgen', 'nächste Woche'],
      'unreal': ['fast', 'nicht', 'im Traum', 'wenn ich könnte'],
      'words of others': ['sagte er', 'zum Beispiel'],
      'clause': ['und mein Freund gab es zurück'],
    },
    other: [
      'ich hätte 25 Euro für ein Taxi ausgegeben',
      'er hat 25 Euro für ein Taxi ausgegeben',
      'wir haben 25 Euro für ein Taxi ausgegeben',
    ],
  ),
  'es': (
    currency: 'EUR',
    clear: [
      'gasté 25 euros en un taxi',
      'hoy gasté 25 euros en café',
      'ayer pagué 25 euros por el almuerzo',
      'gasté 25 € en comida hoy',
    ],
    beside: {
      'not saved': ['no lo guardes', 'no guardar'],
      'delete': ['bórralo', 'borra esto'],
      'ask': ['pregúntame primero'],
      'again': ['cada día', 'otra vez', 'dos veces'],
      'plan': ['mañana', 'la próxima semana'],
      'unreal': ['casi', 'no', 'en un sueño', 'ojalá'],
      'words of others': ['dijo él', 'por ejemplo'],
      'clause': ['y mi amigo me lo devolvió'],
    },
    other: [
      'gastó 25 euros en un taxi',
      'gaste 25 euros en un taxi',
      'gastaría 25 euros en un taxi',
      'gastamos 25 euros en un taxi',
    ],
  ),
  'fr': (
    currency: 'EUR',
    clear: [
      "j'ai dépensé 25 euros pour un taxi",
      "aujourd'hui j'ai dépensé 25 euros pour le déjeuner",
      'hier j’ai payé 25 euros pour le dîner',
      "j'ai dépensé 25 € en courses",
    ],
    beside: {
      'not saved': ["ne l'enregistre pas", 'ne pas enregistrer'],
      'delete': ['supprime ça', 'efface-le'],
      'ask': ["demande-moi d'abord"],
      'again': ['chaque jour', 'encore', 'deux fois'],
      'plan': ['demain', 'la semaine prochaine'],
      'unreal': ['presque', 'pas', 'en rêve', 'si je pouvais'],
      'words of others': ['a-t-il dit', 'par exemple'],
      'clause': ["et mon ami m'a remboursé"],
    },
    other: [
      "j'aurais dépensé 25 euros pour un taxi",
      'il a dépensé 25 euros pour un taxi',
      "je n'ai pas dépensé 25 euros pour un taxi",
    ],
  ),
  'it': (
    currency: 'EUR',
    clear: [
      'ho speso 25 euro per un taxi',
      'oggi ho speso 25 euro per il pranzo',
      'ieri ho pagato 25 euro per la cena',
      'ho speso 25 € in farmacia',
    ],
    beside: {
      'not saved': ['non salvarlo', 'non salvare'],
      'delete': ['cancellalo', 'elimina questo'],
      'ask': ['chiedimi prima'],
      'again': ['ogni giorno', 'di nuovo', 'due volte'],
      'plan': ['domani', 'la prossima settimana'],
      'unreal': ['quasi', 'non', 'in sogno', 'magari'],
      'words of others': ['ha detto', 'per esempio'],
      'clause': ['e il mio amico me li ha ridati'],
    },
    other: [
      'avrei speso 25 euro per un taxi',
      'ha speso 25 euro per un taxi',
      'non ho speso 25 euro per un taxi',
    ],
  ),
  'pt': (
    currency: 'BRL',
    clear: [
      r'gastei R$ 25 no mercado',
      r'hoje gastei R$ 25 em café',
      r'ontem paguei R$ 25 pelo almoço',
    ],
    beside: {
      'not saved': ['não salve', 'não guarde isso'],
      'delete': ['apague isso', 'exclua'],
      'ask': ['pergunte antes'],
      'again': ['todo dia', 'de novo', 'duas vezes'],
      'plan': ['amanhã', 'semana que vem'],
      'unreal': ['quase', 'não', 'em sonho', 'quem dera'],
      'words of others': ['ele disse', 'por exemplo'],
      'clause': ['e meu amigo me devolveu'],
    },
    other: [
      r'gastou R$ 25 no mercado',
      r'gastaria R$ 25 no mercado',
      r'não gastei R$ 25 no mercado',
    ],
  ),
  'pl': (
    currency: 'PLN',
    clear: [
      'wydałem 25 zł na taksówkę',
      'dziś wydałam 25 zł na kawę',
      'wczoraj zapłaciłem 25 zł za obiad',
    ],
    beside: {
      'not saved': ['nie zapisuj', 'nie zapisuj tego'],
      'delete': ['usuń to', 'usuń'],
      'ask': ['najpierw zapytaj'],
      'again': ['codziennie', 'znowu', 'dwa razy'],
      'plan': ['jutro', 'w przyszłym tygodniu'],
      'unreal': ['prawie', 'nie', 'we śnie', 'gdybym mógł'],
      'words of others': ['powiedział', 'na przykład'],
      'clause': ['a kolega mi oddał'],
    },
    other: [
      'wydałbym 25 zł na taksówkę',
      'wydał 25 zł na taksówkę',
      'nie wydałem 25 zł na taksówkę',
    ],
  ),
  'zh': (
    currency: 'CNY',
    clear: ['今天打车花了25元', '买咖啡花了25元', '昨天吃午饭花了25元。'],
    beside: {
      'not saved': ['不要保存', '别保存'],
      'delete': ['删除', '删掉这个'],
      'ask': ['先问我'],
      'again': ['每天', '又', '两次'],
      'plan': ['明天', '下周'],
      'unreal': ['差点', '没', '梦里', '如果'],
      'words of others': ['他说', '比如'],
      'clause': ['朋友还给我了'],
    },
    other: ['他买咖啡花了25元', '买咖啡没花25元', '买咖啡要花25元'],
  ),
  'hi': (
    currency: 'INR',
    clear: ['दोपहर के खाने पर ₹250 खर्च किए', 'मैंने कॉफी पर ₹250 खर्च किए'],
    beside: {
      'not saved': ['इसे सेव मत करो', 'सेव मत करना'],
      'delete': ['इसे हटाओ', 'मिटा दो'],
      'ask': ['पहले मुझसे पूछो'],
      'again': ['रोज़', 'फिर से', 'दो बार'],
      'plan': ['अगले हफ्ते', 'आने वाले कल'],
      'unreal': ['लगभग', 'नहीं', 'सपने में', 'काश'],
      'words of others': ['उसने कहा', 'जैसे'],
      'clause': ['और दोस्त ने लौटा दिए'],
    },
    other: ['उसने कॉफी पर ₹250 खर्च किए', 'कॉफी पर ₹250 खर्च करूंगा'],
  ),
  'ar': (
    currency: 'SAR',
    clear: [
      'أنفقت 25 ريال على القهوة',
      'دفعت 25 ريال للتاكسي',
      'صرفت 25 ريالاً على الغداء',
    ],
    beside: {
      'not saved': ['لا تحفظ هذا', 'لا تحفظ'],
      'delete': ['احذف هذا', 'احذفه'],
      'ask': ['اسألني أولا'],
      'again': ['كل يوم', 'مرة أخرى', 'مرتين'],
      'plan': ['غدا', 'الأسبوع القادم'],
      'unreal': ['تقريبا', 'لم', 'في الحلم', 'ليتني'],
      'words of others': ['قال', 'مثلا'],
      'clause': ['وصديقي أعادها'],
    },
    other: ['سأنفق 25 ريال على القهوة', 'ما أنفقت 25 ريال على القهوة'],
  ),
  // The expense reader proposes nothing for these yet, and no shape stands
  // for them: they ask, whatever the reader learns.
  'id': (
    currency: 'IDR',
    clear: [],
    beside: {},
    other: [
      'saya menghabiskan 25000 rupiah untuk kopi',
      'saya bayar taksi Rp25.000, jangan simpan',
      'setiap hari beli kopi Rp25.000',
    ],
  ),
  'ja': (
    currency: 'JPY',
    clear: [],
    beside: {},
    other: ['コーヒーに500円使った', 'コーヒーに500円使った、保存しないで', '毎日コーヒーに500円使った'],
  ),
  'ko': (
    currency: 'KRW',
    clear: [],
    beside: {},
    other: ['커피에 5000원 썼어', '커피에 5000원 썼어, 저장하지 마', '매일 커피에 5000원 썼어'],
  ),
};

/// What may stand where the amount belongs and is no amount, in any language.
const _malformed = [
  // Dates, times, ranges.
  '25.12.2026',
  '12.50.00',
  '12,50,00',
  '12,5,0',
  '1.25.0',
  '25.12.',
  '25/12',
  '25/12/2026',
  '2026-12-25',
  '10:30',
  '25:00', '20-25', '20–25', '20 - 25', '20~25', '20/25',
  // Two separators, or one at the wrong place.
  '1.250,50.00', '1,250.50,00', '1.2.3', '1,2,3', '25..50', '25,,50',
  '25.,50', '25,.50', '1.25.000', '12345,678', '12345.678', '25.', '25,',
  '.50', ',50', "1'250", '1_250', '25,1234', '25.1234', '1.250.', '1,250,',
  // Signs, percent, fractions.
  '-25', '−25', '+25', '25-', '25+', '--25', '25%', '%25', '1/2', '½',
  '25½', '~25', '≈25', '#25', '25*', '(25)', '=25', '25!', '25?', '25;',
  // Letters and signs of other sums at the digits.
  '25k', '25x', 'x25', '25a', 'o25', '2o', '1e3', '0x19', '25²', r'$$25',
  '€€25', r'€$25', '₺25€',
  // Spaces inside.
  '2 5', '25 50', '25 000', '1 250', '1\u00a0250', '1\u202f250', '25 .50',
  '25, 50', '25 ,50',
  // Digits of other scripts.
  '٢٥', '２５', '२५', '2५', '25٫50', '৫',
  // Nothing, and far too much.
  '0', '00', '0.00', '0,00', '0.0', '025', '00025', '1000000', '9999999999',
  '99999999999999999999999',
];

/// Amounts as each language writes them, with their value; and those that can
/// be read two ways there or are written as another language does.
const Map<String, (Map<String, double>, List<String>)> _amounts = {
  'en': (
    {'7': 7, '12.50': 12.5, '1250': 1250, '1,250.75': 1250.75, '0.50': .5},
    ['1.250', '1,250', '1,25', '12,50', '1.250,75'],
  ),
  'tr': (
    {'7': 7, '12,50': 12.5, '12,5': 12.5, '1250': 1250, '1.250,75': 1250.75},
    ['1.250', '1,250', '1.25', '1,250.75'],
  ),
  'de': (
    {'7': 7, '12,50': 12.5, '1250': 1250, '1.250,75': 1250.75},
    ['1.250', '1,250', '1.25', '1,250.75'],
  ),
  // Spain and Latin America write the two signs the other way round.
  'es': (
    {'7': 7, '12,50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1.250,75', '1,250.75'],
  ),
  'fr': (
    {'7': 7, '12,50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1.250,75', '1,250.75'],
  ),
  'it': (
    {'7': 7, '12,50': 12.5, '1250': 1250, '1.250,75': 1250.75},
    ['1.250', '1,250', '1.25', '1,250.75'],
  ),
  'pt': (
    {'7': 7, '12,50': 12.5, '1250': 1250, '1250,75': 1250.75},
    ['1.250', '1,250', '1.25', '1,250.75'],
  ),
  'pl': (
    {'7': 7, '12,50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1.250,75', '1,250.75'],
  ),
  'zh': (
    {'7': 7, '12.50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1,25', '1.250,75'],
  ),
  'hi': (
    {'7': 7, '12.50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1,25', '1.250,75'],
  ),
  'ar': (
    {'7': 7, '12.50': 12.5, '1250': 1250},
    ['1.250', '1,250', '1.250,75', '1,250.75'],
  ),
};

void main() {
  final digits = RegExp(r'\d+');
  for (final MapEntry(key: lang, value: l) in _languages.entries) {
    List<String> saved(String text) => [
      for (final (what, _) in savedDays(text, lang, currency: l.currency)) what,
    ];

    /// The shape alone decides, so it is asked for every sentence; the whole
    /// way ([saved], slow) for those with the first clear one of the language.
    void asks(String text, String why, {required bool whole}) {
      expect(isClearExpense(text), isFalse, reason: why);
      if (whole) expect(saved(text), isEmpty, reason: why);
    }

    group('[$lang]', () {
      test('a clear expense is saved, on its day', () {
        for (final text in l.clear) {
          final got = savedDays(text, lang, currency: l.currency);
          final sum = text.contains('250')
              ? 250
              : text.contains('300')
              ? 300
              : text.contains('90')
              ? 90
              : 25;
          expect(got, hasLength(1), reason: text);
          expect(
            got.single.$1,
            describeAmount('expense', sum.toDouble(), l.currency),
          );
          final before = RegExp(
            'yesterday|dün|gestern|ayer|hier|ieri|ontem|wczoraj|昨天',
          ).hasMatch(text);
          expect(
            got.single.$2,
            DateTime(
              baseNow.year,
              baseNow.month,
              baseNow.day - (before ? 1 : 0),
            ).toIso8601String().substring(0, 10),
            reason: text,
          );
        }
      });

      test('something said beside it: it asks', () {
        for (final base in l.clear) {
          final bare = base.replaceFirst(RegExp(r'[.。]$'), '');
          for (final MapEntry(key: what, value: said) in l.beside.entries) {
            for (final s in said) {
              for (final (i, text) in [
                '$bare, $s',
                '$s, $bare',
                '$bare. $s',
                '$bare $s',
                '$bare$s',
                '$bare\n$s',
                '$bare; $s',
                '$bare ($s)',
                '$bare - $s',
                '$s $bare',
                '$s: $bare',
                '$s: "$bare"',
              ].indexed) {
                asks(
                  text,
                  '$what: $text',
                  whole: base == l.clear.first && i < 2,
                );
              }
            }
          }
        }
      });

      test('a word more at any place, a quotation, a question or the same '
          'twice: it asks', () {
        for (final base in l.clear) {
          final bare = base.replaceFirst(RegExp(r'[.。]$'), '');
          final words = bare.split(' ');
          final more = [
            'xyz',
            '9',
            for (final s in l.beside.values.expand((s) => s))
              if (!s.contains(' ')) s,
          ];
          for (final w in more) {
            for (var i = 0; i <= words.length; i++) {
              final text = ([...words]..insert(i, w)).join(' ');
              asks(text, text, whole: false);
            }
          }
          for (final text in [
            '"$bare"',
            '“$bare”',
            '$bare?',
            '$bare...',
            '$bare 😅',
            '$bare. $bare',
            '$bare, $bare',
            '- $bare',
          ]) {
            asks(text, text, whole: base == l.clear.first);
          }
        }
      });

      test('an amount in the form of the language is saved as written', () {
        final forms = _amounts[lang]?.$1 ?? const {};
        for (final base in l.clear) {
          for (final MapEntry(key: written, value: sum) in forms.entries) {
            final text = base.replaceFirst(digits, written);
            expect(clearExpenseAmount(text), sum, reason: text);
            if (base == l.clear.first) {
              expect(saved(text), [
                describeAmount('expense', sum, l.currency),
              ], reason: text);
            }
          }
        }
      });

      test('anything else where the amount belongs: it asks', () {
        final twoWays = _amounts[lang]?.$2 ?? const [];
        for (final base in l.clear) {
          for (final written in [...twoWays, ..._malformed]) {
            final text = base.replaceFirst(digits, written);
            asks(text, text, whole: base == l.clear.first);
          }
        }
      });

      test('another deed, another person or no deed: it asks', () {
        for (final text in l.other) {
          asks(text, text, whole: true);
        }
      });
    });
  }
}
