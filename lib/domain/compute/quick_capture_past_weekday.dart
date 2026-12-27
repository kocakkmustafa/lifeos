part of 'quick_capture_parser.dart';

/// "salı günü 300 lira harcadım": geçmiş zamanla söylenen hafta günü en son
/// geçen o gündür; kart günü kaydetmeden önce gösterir. `false` yapılırsa
/// uygulama her hafta gününü yeniden sorar. Kuralın tek yeri burasıdır.
const captureFillsPastWeekday = true;

/// Bir dilin hafta günleri (pazartesiden pazara, katlanmış metinde), "geçen"
/// sözü ([before] / [after]) ve geçmiş zaman biçimi ([past]).
typedef _WeekdayTongue = ({
  List<String> days,
  String before,
  String after,
  String past,
  bool cjk,
});

const Map<String, _WeekdayTongue> _weekdayTongues = {
  'tr': (
    days: [
      'pazartesi',
      'sali',
      'carsamba',
      'persembe',
      'cuma',
      'cumartesi',
      'pazar(?=\\s+(?:gun|sabah|aksam))',
    ],
    before: 'gecen|gectigimiz',
    after:
        "'?(?:da|de|ta|te|n?[iu]n|ki)|"
        "(?:'?(?:da|de|ta|te))?\\s+gun(?:u(?:n[iu]n)?)?",
    // "adım", "yardım", "biletim", "lastik" fiil değildir.
    past:
        '(?!(?:adim|yardim|kendim|kadim|tadim|ardim|derdim|kartim|sirtim|'
        'dostum|ustum|artik|koltuk|fistik|sandik|\\p{L}*(?:lastik|istik))'
        '(?!\\p{L}))\\p{L}*(?:\\p{L}d|[bcfghjklmnprstvyz]t)[iu][mk]|'
        'tuttu|geldi|yatti|odendi|kesildi|surdu|cikti|harcandi|bitti',
    cjk: false,
  ),
  'en': (
    days: [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ],
    before: 'last',
    after: "'s(?=\\s+\\p{L})",
    // "needed", "scheduled", "unpaid" olmuş bir iş değildir.
    past:
        '(?!(?:need|sched|plan|book|expect|suppos|reserv|renew|postpon)\\p{L}*)\\p{L}{2,}(?<!e)ed|'
        'cost|came|sent|left|threw|brought|taught|met|lost|swept|dug|'
        'paid|spent|bought|got|had|went|did|was|were|took|drank|ate|slept|'
        'swam|rode|ran|gave|made|sold|won|walked|jogged|worked|trained|lifted|'
        'cycled|biked|hiked|played|finished|ordered|received|earned|charged|'
        'donated|tipped|deposited|napped|rowed|climbed|danced|stretched|'
        'completed|clocked|logged|covered|managed|picked|grabbed|treated|hit|'
        'reached',
    cjk: false,
  ),
  'de': (
    days: [
      'montag',
      'dienstag',
      'mittwoch',
      'donnerstag',
      'freitag',
      'samstag|sonnabend',
      'sonntag',
    ],
    before: '(?:letzt|vorig|vergangen)e[nr]',
    after: '',
    // "habe", "bin" allein sagen auch Gegenwart ("habe ich Zahnarzt"): erst
    // ein Partizip macht die Vergangenheit.
    past:
        'hatten?|war|waren|ging|lief|trank|schlief|zahlte|kaufte|bezahlte|'
        'bekam|'
        // Nur ein Hilfsverb im selben Satzteil und ein Partizip aus der
        // geschlossenen Liste: "bin ich eingeladen", "habe ich Kiné" sind
        // keine Vergangenheit.
        '(?:habe|hab|hat|haben|habt|hast)(?:\\s+[^\\s,.;]+){0,6}?\\s+'
        '(?:bezahlt|gezahlt|gekauft|eingekauft|ausgegeben|gejoggt|getrunken|'
        'gegessen|geschlafen|trainiert|bekommen|erhalten|verdient|gespendet|'
        'uberwiesen|getankt|gebucht|bestellt|gespielt|gearbeitet|gemacht)|'
        // Mit "sein" nur Bewegung: "ist das Hotel gebucht" ist ein Zustand.
        '(?:bin|ist|sind|seid)(?:\\s+[^\\s,.;]+){0,6}?\\s+'
        '(?:gelaufen|gegangen|geschwommen|gefahren|geradelt|gewandert|gejoggt)',
    cjk: false,
  ),
  'es': (
    days: [
      'lunes',
      'martes',
      'mi[eé]rcoles',
      'jueves',
      'viernes',
      's[aá]bado',
      'domingo',
    ],
    before: 'pasado',
    after: '\\s+pasado',
    past:
        'gast[eé]|pagu[eé]|compr[eé]|corr[ií]|camin[eé]|beb[ií]|tom[eé]|'
        'dorm[ií]|hice|fui|anduve|nad[eé]|entren[eé]|cobr[eé]|recib[ií]|'
        '(?:he|hemos)\\s+\\p{L}+[ai]do',
    cjk: false,
  ),
  'pt': (
    days: [
      'segunda(?:-feira|(?=\\s+passada))',
      'terca(?:-feira|(?=\\s+passada))',
      'quarta(?:-feira|(?=\\s+passada))',
      'quinta(?:-feira|(?=\\s+passada))',
      'sexta(?:-feira|(?=\\s+passada))',
      's[aá]bado',
      'domingo',
    ],
    before: '[uú]ltim[oa]',
    after: '\\s+passad[oa]',
    past:
        'gastei|paguei|comprei|corri|caminhei|bebi|tomei|dormi|fiz|fui|andei|'
        'nadei|treinei|recebi|ganhei',
    cjk: false,
  ),
  'fr': (
    days: [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ],
    before: '',
    after: '\\s+(?:dernier|pass[eé])',
    // "j'ai foot", "je suis au bureau": il faut un participe.
    past:
        "(?:j'ai|on\\s+a|nous\\s+avons)\\s+(?:d[eé]j[aà]\\s+|aussi\\s+|encore\\s+)?"
        // "j'ai kiné / karaté / congé" sont des noms: liste fermée.
        '(?:pay[eé]|achet[eé]|d[eé]pens[eé]|r[eé]gl[eé]|vers[eé]|re[cç]u|gagn[eé]|'
        'mang[eé]|bu|couru|march[eé]|nag[eé]|dormi|pris|fait|command[eé]|'
        'donn[eé]|vir[eé]|retir[eé]|jou[eé]|travaill[eé]|fini|eu|'
        'encaiss[eé]|r[eé]serv[eé]|lou[eé]|p[eé]dal[eé])(?!\\p{L})|'
        '(?:je\\s+suis|nous\\s+sommes|on\\s+est)\\s+'
        '(?:all[eé]|venu|parti|rest[eé]|sorti|rentr[eé]|pass[eé]|arriv[eé])'
        '(?:e|s|es)?',
    cjk: false,
  ),
  'it': (
    days: [
      'luned[iì]',
      'marted[iì]',
      'mercoled[iì]',
      'gioved[iì]',
      'venerd[iì]',
      'sabato',
      'domenica',
    ],
    before: 'scors[oa]',
    after: '\\s+(?:scors|passat)[oa]',
    // "ho appuntamento" bir şimdiki zamandır: ortaç gerekir.
    past:
        // "ho partita", "ho calcetto", "ho corso per principianti" ad olur:
        // kapalı ortaç listesi.
        '(?:ho|abbiamo)\\s+(?:gi[aà]\\s+)?(?:speso|pagato|comprato|preso|fatto|'
        'bevuto|mangiato|camminato|nuotato|dormito|ricevuto|guadagnato|vinto|'
        'versato|giocato|lavorato|pedalato|ordinato|prenotato|donato|incassato|'
        'visto|corso\\s+tutt\\p{L}*)|'
        'sono\\s+andat[oa]|mi\\s+sono\\s+allenat[oa]',
    cjk: false,
  ),
  // Endonezcede fiil zaman taşımaz; "minggu" hafta da demektir.
  'id': (
    days: [
      'senin',
      'selasa',
      'rabu',
      'kamis',
      'jumat',
      'sabtu',
      '(?<=hari\\s)minggu',
    ],
    before: '',
    after: '\\s+(?:yang\\s+)?(?:lalu|kemarin)',
    past: 'sudah|telah|tadi',
    cjk: false,
  ),
  'pl': (
    days: [
      'poniedział(?:ek|ku)',
      'wtor(?:ek|ku)',
      'środ[aęy]',
      'czwart(?:ek|ku)',
      'piąt(?:ek|ku)',
      'sobot[aęy]',
      'niedziel[aęi]',
    ],
    before: '(?:zeszł|ubiegł)(?:y|ym|ą|ej|a)',
    after: '',
    past: '\\p{L}+(?:łem|łam|liśmy|łyśmy)',
    cjk: false,
  ),
  'hi': (
    days: [
      'सोमवार',
      'मंगलवार',
      'बुधवार',
      'गुरुवार',
      'शुक्रवार',
      'शनिवार',
      'रविवार',
    ],
    before: 'पिछले',
    after: '',
    past:
        'था|थी|थे|किया|किए|दिया|दिए|पिया|पी|लिया|खरीदा|दौड़ा|चला|सोया|मिला|मिले',
    cjk: false,
  ),
  'ar': (
    days: [
      'ال[اإ]ثنين',
      'الثلاثاء',
      'ال[أا]ربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'ال[أا]حد',
    ],
    before: '',
    after: '\\s+الماضي',
    past:
        'دفعت|اشتريت|شربت|ركضت|جريت|مشيت|نمت|صرفت|[أا]نفقت|استلمت|تمرنت|سبحت|كسبت',
    cjk: false,
  ),
  'ja': (
    days: ['月曜日?', '火曜日?', '水曜日?', '木曜日?', '金曜日?', '土曜日?', '日曜日?'],
    before: '',
    after: '',
    // "したい", "買いたかった": istek geçmiş değildir.
    // "使ったら" koşuldur; "使ったけど" geçmiştir.
    past: '[っいしたんべ]た(?![いくら]|かった)|んだ|ました',
    cjk: true,
  ),
  'zh': (
    days: [
      '(?:星期|礼拜|禮拜|周|週)一',
      '(?:星期|礼拜|禮拜|周|週)二',
      '(?:星期|礼拜|禮拜|周|週)三',
      '(?:星期|礼拜|禮拜|周|週)四',
      '(?:星期|礼拜|禮拜|周|週)五',
      '(?:星期|礼拜|禮拜|周|週)六',
      '(?:星期|礼拜|禮拜|周|週)[日天]',
    ],
    before: '',
    after: '',
    past: '了',
    cjk: true,
  ),
  'ko': (
    days: ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'],
    before: '지난',
    after: '',
    past: '[했썼샀갔왔잤뛰었았됐냈렸셨]',
    cjk: true,
  ),
};

// Gelecek, istek, koşul, tekrar ya da sınır söyleyen sözler: gün sorulur.
final _weekdayNotPast = _dayRe(
  // "bacak", "yiyecekler" fiil değildir; "-ecekti", "-meliydi", "-ebilirdi"
  // olmamış işi söyler.
  '\\p{L}+(?:acag|eceg)\\p{L}+|(?!icecek|yiyecek|giyecek)\\p{L}{2,}(?:acak|ecek)(?:t[iu]\\p{L}*)?|'
      '\\p{L}+s[ae]yd\\p{L}*|\\p{L}+m[ae]liyd\\p{L}*|\\p{L}+[ae]bilird\\p{L}*|'
      'lazim|gerek\\p{L}*|her|'
      'beri|kadar|icin|bu|haftaya|gelecek|onumuzdeki|onceki|indirim\\p{L}*|'
      "will|gonna|going\\s+to|need|needs|have\\s+to|got\\s+to(?!\\s+(?:the|my|a|an|work|school|home|bed)(?!\\p{L}))|gotta|"
      "\\p{L}+'ve\\s+got|should|if|every|each|"
      "this|by|until|till|since|before|after|black|good|for\\s+\\p{L}+day|"
      "i'll|we'll|jeden|jede|bis|seit|ab|fur|werde|kommend\\p{L}*|n[aä]chst\\p{L}*|"
      'diesen|cada|todos|hasta|desde|pr[oó]xim[oa]|este|voy|viene|todas?|at[eé]|'
      'vou|chaque|tous|jusqu\\p{L}*|depuis|prochaine?|vais|ogni|fino|prossim[oa]|'
      'questo|quest[ao]|setiap|sampai|sejak|depan|ini|akan|każd\\p{L}+|przyszł\\p{L}+|'
      'następn\\p{L}+|हर|अगले|इस|كل|القادم|المقبل|هذا|حتى|منذ|'
      // Bir önceki haftanın günü: hangi gün olduğu sorulur.
      'vorletzt\\p{L}*|antepasad[oa]|przedzeszł\\p{L}*|przedostatni\\p{L}*|'
      'avant-derni\\p{L}*|terzultim[oa]|penultim[oa]|pen[uú]ltim[oa]|'
      'vorvergangen\\p{L}*|قبل|पिछले\\s+से|'
      // Konjunktiv: katlama "ä"yı silmez; "hatte" (geçmiş) burada değildir.
      'hätte\\p{L}*|wäre\\p{L}*',
  '|たい|たかった|毎|今週|来週|先週|から|まで|每|下|上|这|這|本|매주|이번|다음|까지|부터|저번\\s*주|지난\\s*주',
);

final _weekBeforeLast = RegExp('지지난|先[々先]週|上上(?:周|週|星期|礼拜|禮拜)');

final _weekdayPatterns = {
  for (final MapEntry(key: lang, value: t) in _weekdayTongues.entries)
    lang: (
      day: () {
        final days = [for (final d in t.days) '($d)'].join('|');
        final before = t.before.isEmpty ? '(\$.)?' : '((?:${t.before})\\s+)?';
        final after = t.after.isEmpty ? '(\$.)?' : '(${t.after})?';
        final body = '$before(?:$days)$after';
        return t.cjk
            ? RegExp(body, unicode: true)
            : RegExp(
                '(?<![\\p{L}\\p{M}\\d])$body'
                "(?![\\p{L}\\p{M}'-])",
                unicode: true,
              );
      }(),
      past: t.cjk ? RegExp(t.past, unicode: true) : _dayRe(t.past),
    ),
};

/// Geçmişi açıkça söyleyen "geçen" sözü mü? ("salı günü"ndeki ek değildir.)
bool _saysLast(String? before, String? after) =>
    before != null ||
    (after != null &&
        RegExp('pas|dern|scors|lalu|kemarin|الماضي').hasMatch(after));

/// Metindeki tek hafta günü geçmişte kaldıysa yeri ve günü; değilse null
/// (sorulur). [text] katlanmıştır, çözülen öbür günler silinmiştir.
({RegExpMatch match, DateTime date})? _lastWeekday(
  String text,
  DateTime today,
  String? lang,
) {
  if (!captureFillsPastWeekday) return null;
  // Endonezcede "cuma" "yalnız" demektir: Türkçe günler orada aranmaz.
  for (final tongue in {?lang, if (lang != 'id') 'tr', 'en'}) {
    final p = _weekdayPatterns[tongue];
    if (p == null) continue;
    final found = p.day.allMatches(text).toList();
    if (found.isEmpty) continue;
    if (found.length > 1) return null;
    final m = found.single;
    final rest = _blank(text, [(m.start, m.end)], ' ');
    if (_weekdayNotPast.hasMatch(rest) ||
        _dayPastVague.hasMatch(rest) ||
        _dayVague.hasMatch(rest) ||
        _dayVagueCommon.hasMatch(rest) ||
        (_dayVagueByLanguage[lang]?.hasMatch(rest) ?? false)) {
      return null;
    }
    // "지지난", "先々週": "geçen"in içinde bir önceki hafta saklıdır.
    if (_weekBeforeLast.hasMatch(text)) return null;
    final last = _saysLast(m[1], m[9]);
    if (!last && !p.past.hasMatch(rest)) return null;
    final weekday = [
      for (var i = 0; i < 7; i++)
        if (m[i + 2] != null) i + 1,
    ].single;
    final ago = (today.weekday - weekday) % 7;
    // Bugünün adı: bugün mü, geçen hafta mı belli değil.
    if (ago == 0 && !last) return null;
    return (match: m, date: captureDaysBefore(today, ago == 0 ? 7 : ago));
  }
  return null;
}
