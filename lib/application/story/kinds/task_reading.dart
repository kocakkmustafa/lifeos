/// L2-081 — what the rule path reads as a task in one part: the person's own
/// to-do (an order, "I will", "I need to", "-acağım", "-malıyım", a list
/// mark) or the person's own completion ("bitirdim", "I finished", a done
/// mark), the task's words, and the forward day words. Pure Dart.
///
/// Everything else is no task: a wish, a goal, a condition, a regret, a
/// forecast, another person's action, a thing that ran out or ended ("Maç
/// bitti"). Nothing is guessed: a day the words do not give as ONE forward
/// day is asked.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/domain/routing/message_router.dart';

/// Open (still to do) or done.
enum TaskState {
  open('storyTaskStateOpen'),
  done('storyTaskStateDone');

  const TaskState(this.option);

  /// The option key of the strip's choice.
  final String option;

  static TaskState? ofOption(Object? v) {
    for (final s in values) {
      if (s.option == v) return s;
    }
    return null;
  }
}

// --- words -----------------------------------------------------------------

/// Lower case with the same length as [s], so a place in it is a place in
/// [s]. The Turkish I and İ fold to ı and i only in Turkish ([tr]).
String taskLower(String s, {bool tr = false}) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final l = switch (c) {
      'I' when tr => 'ı',
      'İ' => 'i',
      _ => c.toLowerCase(),
    };
    b.write(l.length == c.length ? l : c);
  }
  return b.toString();
}

const _from = 'ıişğüöçâîûéèêáàíóúñäß';
const _to = 'iisguocaiueeeaaiounas';

String _fold(String w) {
  final b = StringBuffer();
  for (final r in w.runes) {
    final c = String.fromCharCode(r);
    final i = _from.indexOf(c);
    b.write(i >= 0 ? _to[i] : c);
  }
  return b.toString();
}

/// Folded for comparing names: lower case, no marks, single spaces.
String taskNameKey(String s) => _fold(
  taskLower(withoutCircumflex(s).trim(), tr: true),
).replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();

const _stop = {
  'the', 'a', 'an', 'my', 'to', 'with', 'of', 'for', 'and', 'task', 'on', //
  'bir', 've', 'ile', 'icin', 'gorev', 'gorevi', 'gorevini', 'de', 'da', //
  'den', 'der', 'die', 'das', 'el', 'la', 'los', 'las', 'y', 'und', //
  'it', 'this', 'that', 'everything', 'all', 'them', 'bunu', 'sunu', //
  'onu', 'hepsini', 'her', 'seyi', 'lazim', 'gerek', 'gerekiyor', 'please',
  'lutfen',
};

/// Imperatives a to-do begins (English) or ends (Turkish) with; folded.
const _orderVerbs = {
  // Turkish
  'yaz', 'ara', 'al', 'gonder', 'ode', 'bitir', 'gotur', 'getir', 'yap', //
  'hazirla', 'oku', 'git', 'gel', 'temizle', 'yika', 'yikat', 'duzelt', //
  'bak', 'sor', 'soyle', 'ver', 'bul', 'cagir', 'ekle', 'cikar', 'sil', //
  'yenile', 'topla', 'izle', 'calis', 'ugra', 'besle', 'sula', 'yolla', //
  'kaydol', 'basvur', 'doldur', 'imzala', 'yazdir', 'tara', 'ayarla', //
  'planla', 'hatirlat', 'et', 'tamamla', 'hallet', 'ogren', 'pisir', //
  'degistir', 'iade', 'ilet', 'sat', 'kes', 'ayir', 'kur', 'tak', 'koy',
  // English
  'call', 'buy', 'write', 'finish', 'send', 'pay', 'book', 'clean', //
  'return', 'renew', 'pick', 'take', 'bring', 'fix', 'email', 'check', //
  'submit', 'order', 'prepare', 'read', 'visit', 'meet', 'go', 'do', 'get', //
  'make', 'cook', 'wash', 'review', 'schedule', 'cancel', 'print', 'sign', //
  'file', 'update', 'study', 'practice', 'feed', 'water', 'text', 'reply', //
  'mail', 'post', 'start', 'organize', 'ask', 'tell', 'collect', 'drop', //
  'deliver', 'sell', 'register', 'apply', 'change', 'charge', 'empty', //
  'vacuum', 'iron', 'repair', 'install', 'download', 'upload', 'phone', //
  'remind', 'see', 'learn', 'plan', 'tidy', 'sort', 'fill', 'clear', //
  'invoice', 'contact', 'confirm', 'arrange',
};

/// English orders that are as often a noun or a past form ("Order
/// arrived", "Read two chapters"); folded.
const _nounVerbs = {
  'order', 'mail', 'post', 'book', 'study', 'change', 'water', 'read', //
  'file', 'text',
};

/// First-person completions; folded.
const _doneVerbs = {
  // Turkish
  'bitirdim', 'bitirdik', 'tamamladim', 'tamamladik', 'hallettim', //
  'hallettik', 'yaptim', 'yaptik', 'gonderdim', 'gonderdik', 'aradim', //
  'aradik', 'odedim', 'odedik', 'aldim', 'aldik', 'ettim', 'ettik', //
  'yolladim', 'getirdim', 'goturdum', 'temizledim', 'yikadim', //
  'hazirladim', 'yazdim', 'duzelttim', 'yeniledim', 'imzaladim', //
  'doldurdum', 'teslim',
  // Spanish (first person)
  'termine', 'complete', 'hice', 'envie', 'llame', 'pague', 'compre', //
  'escribi', 'limpie',
};

/// English completions after "I".
const _doneEn = {
  'finished', 'completed', 'did', 'sent', 'called', 'paid', 'submitted', //
  'wrote', 'returned', 'booked', 'cleaned', 'fixed', 'bought', 'made', //
  'delivered', 'emailed', 'mailed', 'renewed', 'washed', 'cooked', //
  'prepared', 'cancelled', 'canceled', 'signed', 'printed', 'checked', //
  'ticked', 'crossed', 'picked', 'took', 'brought', 'repaired',
};

/// German completions after "ich habe".
const _doneDe = {
  'erledigt', 'abgeschlossen', 'gemacht', 'geschickt', 'bezahlt', //
  'angerufen', 'geschrieben', 'gekauft',
};

/// Completions that close any open task their words name; folded.
const _genericDone = {
  'done', 'bitirdim', 'bitirdik', 'tamamladim', 'tamamladik', 'hallettim', //
  'hallettik', 'finished', 'completed', 'did', 'ticked', 'crossed', //
  'erledigt', 'abgeschlossen', 'gemacht', 'termine', 'complete', 'hice',
};

/// Turkish completions too general to say which task ("kilo aldım", "hata
/// yaptım"): they only close an open task of the same verb, never a done
/// task of their own; folded.
const _closeOnlyDone = {'aldim', 'aldik', 'ettim', 'ettik', 'yaptim', 'yaptik'};

/// The order a completion is the past of, where no Turkish stem gives it.
const _doneBase = {
  'sent': 'send', 'called': 'call', 'paid': 'pay', 'submitted': 'submit', //
  'wrote': 'write', 'returned': 'return', 'booked': 'book', 'cleaned': 'clean',
  'fixed': 'fix', 'bought': 'buy', 'made': 'make', 'delivered': 'deliver', //
  'emailed': 'email', 'mailed': 'mail', 'renewed': 'renew', 'washed': 'wash',
  'cooked': 'cook', 'prepared': 'prepare', 'cancelled': 'cancel', //
  'canceled': 'cancel', 'signed': 'sign', 'printed': 'print', //
  'checked': 'check', 'picked': 'pick', 'took': 'take', 'brought': 'bring', //
  'repaired': 'repair',
  'geschickt': 'schicken', 'bezahlt': 'bezahlen', 'angerufen': 'anrufen', //
  'geschrieben': 'schreiben', 'gekauft': 'kaufen',
  'envie': 'enviar', 'llame': 'llamar', 'pague': 'pagar', 'compre': 'comprar',
  'escribi': 'escribir', 'limpie': 'limpiar',
};

/// A Turkish first-person past ("yazdım") and its stem ("yaz").
final _trPast = RegExp(r'^(\p{L}+?)[dt][iu][mk]$', unicode: true);

/// What may follow a Turkish stem in an open task ("yaz", "yazacağım",
/// "yazmalıyım", "yazmam lazım"); folded.
final _trStemRest = RegExp(
  r'^(?:|y?acag\p{L}*|y?eceg\p{L}*|y?acak|y?ecek|'
  r'mal\p{L}*|mel\p{L}*|mam\p{L}*|mem\p{L}*|mak|mek)$',
  unicode: true,
);

/// Does a done sentence with the completion words [doneVerbs] (folded, from
/// [TaskReading.doneVerbs]) close the open task [openTitle]? A generic
/// completion ("bitirdim", "finished", "done:") closes any; any other only
/// a task of the same verb ("raporu yazdım" closes "raporu yaz", never
/// "raporu gönder").
bool taskDoneFits(List<String> doneVerbs, String openTitle) {
  if (doneVerbs.any(_genericDone.contains)) return true;
  final open = taskNameKey(openTitle).split(' ');
  for (final v in doneVerbs) {
    if (_doneBase[v] case final base?) {
      if (open.contains(base)) return true;
      continue;
    }
    final stem = _trPast.firstMatch(v)?.group(1) ?? v;
    for (final w in open) {
      if (w.startsWith(stem) &&
          _trStemRest.hasMatch(w.substring(stem.length))) {
        return true;
      }
    }
  }
  return false;
}

/// A done sentence that is saved only as the close of an open task.
bool taskDoneNeedsClose(List<String> doneVerbs) =>
    doneVerbs.isNotEmpty && doneVerbs.every(_closeOnlyDone.contains);

bool _isVerb(String folded) =>
    _orderVerbs.contains(folded) ||
    _doneVerbs.contains(folded) ||
    _doneEn.contains(folded) ||
    _doneDe.contains(folded) ||
    _doneBase.containsValue(folded) ||
    _trFuture.hasMatch(folded) ||
    _trMust.hasMatch(folded);

/// The words of a title that name the thing: no articles, no verbs, no
/// "task".
Set<String> taskWords(String title) => {
  for (final w in taskNameKey(title).split(' '))
    if (w.length >= 2 && !_stop.contains(w) && !_isVerb(w)) w,
};

/// Two words are the same thing: equal, or one is the other with a short
/// ending (Turkish case: "rapor", "raporu"), the shorter at least four
/// letters.
bool _sameWord(String a, String b) {
  if (a == b) return true;
  final (s, l) = a.length <= b.length ? (a, b) : (b, a);
  return s.length >= 4 && l.startsWith(s) && l.length - s.length <= 4;
}

/// Does a done sentence's [done] name the open task [open]? Every word of
/// each meets a word of the other: nothing of the task is missing and
/// nothing else is said.
bool taskWordsMeet(Set<String> done, Set<String> open) =>
    done.isNotEmpty &&
    open.isNotEmpty &&
    open.every((o) => done.any((d) => _sameWord(o, d))) &&
    done.every((d) => open.any((o) => _sameWord(o, d)));

const _l = r'(?<![\p{L}\p{N}])';
const _r = r'(?![\p{L}\p{N}])';

RegExp _re(String body) => RegExp('$_l(?:$body)$_r', unicode: true);

final _token = RegExp(r"[\p{L}\p{N}']+", unicode: true);

/// "-acağım", "-eceğiz" (folded).
final _trFuture = RegExp(r'(?:acag|eceg)(?:im|iz)$');

/// "-malıyım", "-meliyiz" (folded).
final _trMust = RegExp(r'(?:mal|mel)(?:iyim|iyiz)$');

/// "-mam lazım", "-mek gerek" (folded words).
final _trNeedStem = RegExp(r'(?:mam|mem|mak|mek|mamiz|memiz)$');
const _trNeed = {'lazim', 'gerek', 'gerekiyor', 'sart'};

/// Words before the order of a clause that are no part of it.
const _skipFirst = {
  'or',
  'and',
  'then',
  'also',
  'plan',
  'for',
  'veya',
  've',
  'sonra',
  'oder',
  'und',
  'o',
  'y',
};

/// A number with a measure in a done sentence: another kind's record (a
/// run, water, sleep), never a task.
final taskMeasure = RegExp(
  r'\d+(?:[.,]\d+)?\s*(?:km|m|mi|miles?|min|minutes?|dk|dakika|saat|hours?|'
  r'h|kg|g|gr|lt|l|litre|liter|ml|adım|steps?|kcal|kalori|bardak|glass(?:es)?|'
  r'cups?|fincan)(?![\p{L}])',
  unicode: true,
);

/// A leading mark of a task list ("görev:", "todo -").
final _openMark = RegExp(
  r'^\s*(?:görev|yapılacaklar|yapılacak|yapilacak|todo|to-do|to do|task|'
  r'aufgabe|tarea|plan(?: for [^:]{1,30})?|planı|haftanın planı)\s*[:\-–]\s*',
  unicode: true,
);

/// A leading mark of a done list ("yapıldı:", "done:").
final _doneMark = RegExp(
  r'^\s*(?:yapıldı|yapildi|tamamlandı|tamamlandi|done|erledigt|hecho)'
  r'\s*[:\-–]\s*',
  unicode: true,
);

/// Words that make a part no to-do of the person: a wish, a goal, a
/// condition, a regret.
final _notMine = _re(
  r"istiyorum|istiyoruz|isterim|isterdim|hedefim|hedefimiz|hedef|amacım|"
  r'amacim|eğer|eger|keşke|keske|if|unless|goal|want|wanna|would like|hope|'
  r"wish|should have|should've|could have|would have|wenn|falls|ziel|"
  r'möchte|quiero|meta|objetivo|ojalá',
);

/// A negated plan of the person: "I will not", "never", "won't";
/// "don't forget to" is no negation.
final _enNot = _re(r"not|never|no longer|cannot|\p{L}+n't");
final _enDontForget = _re(r"don't forget");
final _deNot = _re(r'nicht|nie|niemals|kein\p{L}*');
final _esNot = _re(r'no|nunca|jamás|jamas');

/// Turkish negation in a verb (folded): "-mayacağım", "-memeli", "-maz".
final _trNot = RegExp(r'(?:ma|me)(?:yacak|yacag|yecek|yeceg|mali|meli)');
final _trNotAorist = RegExp(r'^\p{L}{2,}m[ae]z$', unicode: true);
const _trNotAoristNouns = {'namaz'};

bool _negated(String low, String language) => switch (language) {
  'en' => _enNot.hasMatch(low.replaceAll(_enDontForget, '')),
  'de' => _deNot.hasMatch(low),
  'es' => _esNot.hasMatch(low),
  'tr' => _words(low).any(
    (w) =>
        _trNot.hasMatch(w.$3) ||
        (_trNotAorist.hasMatch(w.$3) && !_trNotAoristNouns.contains(w.$3)),
  ),
  _ => false,
};

/// A modal before a state, not an action: "I will be late", "evde
/// olacağım", "zu Hause sein", "voy a estar".
final _enState = RegExp(
  r"(?:(?<![\p{L}])(?:will|going to|need to|have to|must|should|got to|"
  r"gotta)|'ll)\s+(?:be|stay|remain|feel)(?![\p{L}])",
  unicode: true,
);
final _esState = _re(
  r'(?:voy a|tengo que|debo|necesito)\s+(?:estar|ser|quedarme)',
);
const _deState = {'sein', 'bleiben'};
final _trState = RegExp(r'^(?:ol|kal)(?:acag|acak|mal|mam|mak)');

bool _stateOnly(String low, String language) => switch (language) {
  'en' => _enState.hasMatch(low),
  'es' => _esState.hasMatch(low),
  'de' => _deState.contains(_words(low).lastOrNull?.$3),
  'tr' => _words(low).any((w) => _trState.hasMatch(w.$3)),
  _ => false,
};

/// A past form without a subject ("Heute den Bericht geschrieben", "Ayer
/// fui al cine"): a thing that happened, never an open task (folded).
final _deParticiple = RegExp(r'^ge\p{L}{2,}t$', unicode: true);
const _deParticiples = {
  'geschrieben', 'gegangen', 'gegessen', 'gelesen', 'gesehen', 'getrunken', //
  'gefahren', 'gesprochen', 'gefunden', 'genommen', 'gegeben', 'geholfen', //
  'getroffen', 'gelaufen', 'geschlafen', 'gekommen', 'geblieben', //
  'gewaschen', 'angerufen', 'abgeschlossen',
};
const _dePast = {'gestern', 'vorgestern'};
const _esPast = {
  'ayer', 'anoche', 'anteayer', 'fui', 'fue', 'fuimos', 'fueron', 'hice', //
  'hizo', 'hicimos', 'tuve', 'tuvo', 'estuve', 'estuvo', 'comi', 'vi', //
  'vimos', 'lei', 'sali', 'llegue', 'termine', 'complete', 'envie', 'llame', //
  'pague', 'compre', 'escribi', 'limpie',
};

bool _past(String low, String language) {
  final words = _words(low);
  if (words.isEmpty) return false;
  return switch (language) {
    'de' =>
      words.any((w) => _dePast.contains(w.$3)) ||
          _deParticiples.contains(words.last.$3) ||
          _doneDe.contains(words.last.$3) ||
          _deParticiple.hasMatch(words.last.$3),
    'es' => words.any((w) => _esPast.contains(w.$3)),
    _ => false,
  };
}

/// German: another person's action in a "dass" clause ("Ich habe gehört,
/// dass ...").
final _deThat = _re('dass');

/// A condition word: a part holding one makes an order next to it in the
/// same sentence conditional ("If it rains tomorrow, | call mom").
final _ifWord = _re('if|unless|in case|eğer|eger|wenn|falls|sofern');
final _esIf = _re('si');

/// Does [text] (one part, in [language]) hold a condition?
bool taskCondition(String text, String language) {
  final low = taskLower(text, tr: language == 'tr');
  return _ifWord.hasMatch(low) ||
      (language == 'es' && _esIf.hasMatch(low)) ||
      (language == 'tr' && _trIf.hasMatch(low));
}

/// A Turkish condition: "yağarsa", "gelirse", "olursa", "yağmazsa",
/// "yattıysa", "geldiyse".
final _trIf = _re(
  r'\p{L}+(?:[ıiuü]?r|[ae]r|m[ae]z|[dt][ıiuü]y)(?:sa|se)(?:m|n|k|nız|niz)?',
);

/// English: "I will", "I need to", "remind me to" at the start of the
/// clause; never "I should have".
final _enModal = RegExp(
  r"^\s*(?:(?:i\s+(?:will|need to|have to|must|should|am going to|"
  r"plan to|got to|gotta)|i'll|i'm going to|i've got to|"
  r"remind me to|don't forget to|need to|have to)\s+)(?!have\b)",
  unicode: true,
);

/// German and Spanish modals of the person.
final _deModal = RegExp(r'^\s*ich\s+(?:muss|werde|sollte)\s+', unicode: true);
final _esModal = RegExp(
  r'^\s*(?:tengo que|voy a|necesito|debo)\s+',
  unicode: true,
);

/// Words that are no part of the task's name at the start or end.
final _leadIn = RegExp(
  r'^\s*(?:(?:plan(?: for)?|planı)\s*[:\-–]?\s*)?'
  r"(?:(?:i\s+)?(?:need to|have to|must|will|'ll|am going to|'m going to|"
  r"plan to|should|got to|gotta)\s+|i'll\s+|i\s+|remind me to\s+|"
  r"don't forget to\s+|(?:i've|i have|have|'ve)\s+|just\s+|finally\s+|"
  r"veya\s+|or\s+|ya da\s+|oder\s+|also\s+|then\s+|"
  r"already\s+|(?:i'm|i am)\s+done\s+with\s+|ich\s+(?:muss|werde|sollte|"
  r'habe)\s+|tengo que\s+|voy a\s+|necesito\s+|debo\s+)*',
  unicode: true,
);
final _tailWords = RegExp(
  r'(?:\s+(?:please|lütfen|on|by|until|kadar|günü|with|am|el|ve|and|und|y|'
  r'lazım|lazim|gerek|gerekiyor|da|de))+$',
  unicode: true,
);
final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _edgePunct = RegExp(r'^[\s,.;:!?\-–]+|[\s,.;:!?\-–]+$');

// --- forward days ----------------------------------------------------------

const _weekdays = <String, int>{
  'pazartesi': 1, 'salı': 2, 'çarşamba': 3, 'perşembe': 4, 'cuma': 5, //
  'cumartesi': 6, 'pazar': 7,
  'monday': 1, 'tuesday': 2, 'wednesday': 3, 'thursday': 4, 'friday': 5,
  'saturday': 6, 'sunday': 7,
  'montag': 1, 'dienstag': 2, 'mittwoch': 3, 'donnerstag': 4, 'freitag': 5,
  'samstag': 6, 'sonntag': 7,
  'lunes': 1, 'martes': 2, 'miércoles': 3, 'jueves': 4, 'viernes': 5,
  'sábado': 6, 'domingo': 7,
};

final _dayAfter = _re(
  r'öbür gün|yarından sonra|the day after tomorrow|day after tomorrow|'
  r'übermorgen|pasado mañana',
);
final _today = _re(r'bugün(?:e|den|ün)?|today|tonight|bu akşam|heute|hoy');
final _tomorrow = _re(
  r'yarın(?:a|dan|ki)?|tomorrow|(?<!am |guten |heute )morgen|'
  r'(?<!la |esta |por la )mañana',
);
final _nextWeekend = _re(
  r'haftaya hafta ?sonu(?:na|nda)?|gelecek hafta ?sonu(?:na|nda)?|'
  r'next weekend|nächstes wochenende',
);
final _thisWeekend = _re(
  r'bu hafta ?sonu(?:na|nda)?|hafta ?sonu(?:na|nda)?|this weekend|'
  r'dieses wochenende|este fin de semana',
);
final _thisWeek = _re(r'bu hafta(?:ya)?|this week|diese woche|esta semana');
final _nextWeek = _re(
  r'haftaya|gelecek hafta|önümüzdeki hafta|next week|nächste woche|'
  r'la próxima semana|la semana que viene',
);

/// "Next" before a weekday: the weekday of next week.
const _nextNamed =
    '(?:next |gelecek |önümüzdeki |(?:am )?nächsten |nächste |kommenden |'
    '(?:el )?próximo )';
final _nextNamedAt = RegExp('^$_nextNamed', unicode: true);

final _weekday = _re(
  // Turkish names take a case ending, except "pazar" (also "market").
  '(?:$_nextNamed|on |am |el |by )?(?:'
  '(?:pazartesi|salı|çarşamba|perşembe|cumartesi|cuma)'
  "(?:'?(?:ya|ye|a|e|dan|den))?(?: günü)?(?: kadar)?|pazar(?: günü)?|"
  'monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
  'montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag|'
  'lunes|martes|miércoles|jueves|viernes|sábado|domingo)',
);

/// A day the forward words do not read: a date, a month, a year.
final _otherDate = _re(
  r'\d{1,2}[./-]\d{1,2}(?:[./-]\d{2,4})?|\d{1,2}(?:st|nd|rd|th)|'
  r"\d{1,2}\s*'?(?:ocak|şubat|mart|nisan|mayıs|haziran|temmuz|ağustos|eylül|"
  r'ekim|kasım|aralık|january|february|march|april|may|june|july|august|'
  r"september|october|november|december)\p{L}*(?:'\p{L}+)?|"
  r'(?:january|february|march|april|june|july|august|september|october|'
  r'november|december)(?:\s+\d{1,2})?|'
  r'ocak\p{L}*|şubat\p{L}*|nisan\p{L}*|mayıs\p{L}*|haziran\p{L}*|'
  r'temmuz\p{L}*|ağustos\p{L}*|eylül\p{L}*|kasım\p{L}*|aralık\p{L}*|'
  r'next month|this month|end of the month|next year|'
  r'gelecek ay\p{L}*|önümüzdeki ay\p{L}*|bu ay\p{L}*|ay sonu\p{L}*|'
  r'seneye|gelecek yıl\p{L}*|nächsten monat|el próximo mes|'
  r'el mes que viene',
);

/// Where [low] names a day the forward words do not read.
List<(int, int)> taskOtherDates(String low) => [
  for (final m in _otherDate.allMatches(low)) (m.start, m.end),
];

int? _weekdayOf(String match) {
  for (final w in match.split(RegExp(r"[\s']+"))) {
    if (_weekdays[w] case final d?) return d;
    // Case endings: the longest name the word begins with.
    String? best;
    for (final n in _weekdays.keys) {
      if (w.startsWith(n) && (best == null || n.length > best.length)) {
        best = n;
      }
    }
    if (best != null && best != 'pazar') return _weekdays[best];
  }
  return null;
}

DateTime _sundayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day + (7 - d.weekday));

/// ISO week 'yyyy-Www' of the calendar day of [d] (UTC date arithmetic:
/// no clock change moves it).
String taskWeekOf(DateTime d) {
  final day = DateTime.utc(d.year, d.month, d.day);
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final first = DateTime.utc(thursday.year, 1, 1);
  final n = (thursday.difference(first).inDays ~/ 7) + 1;
  return '${thursday.year}-W${n.toString().padLeft(2, '0')}';
}

/// A week the words name.
enum TaskWeek { current, next }

/// The last week named in [low], or null.
TaskWeek? taskWeekIn(String low) {
  TaskWeek? out;
  var at = -1;
  final taken = <(int, int)>[];
  for (final (re, w) in [
    (_nextWeekend, TaskWeek.next),
    (_thisWeekend, TaskWeek.current),
    (_thisWeek, TaskWeek.current),
    (_nextWeek, TaskWeek.next),
  ]) {
    for (final m in re.allMatches(low)) {
      if (taken.any((t) => m.start < t.$2 && t.$1 < m.end)) continue;
      taken.add((m.start, m.end));
      if (m.start > at) (at, out) = (m.start, w);
    }
  }
  return out;
}

/// The forward day a part names. [spans]: where the day words stand. [ask]:
/// day words that do not give one day.
class TaskDayReading {
  const TaskDayReading({
    this.date,
    this.week,
    this.spans = const [],
    this.ask = false,
  });
  final DateTime? date;
  final String? week;
  final List<(int, int)> spans;
  final bool ask;
  bool get said => spans.isNotEmpty;

  /// From the first to the last day word: every word that decides the day.
  (int, int)? get span => spans.isEmpty
      ? null
      : (
          spans.map((s) => s.$1).reduce((a, b) => a < b ? a : b),
          spans.map((s) => s.$2).reduce((a, b) => a > b ? a : b),
        );
}

/// The forward day [low] (lower case of a part) names, from [today] (the
/// story's local day). [carried]: the week an earlier part named, for a
/// weekday of this part only.
TaskDayReading readTaskDay(String low, DateTime today, {TaskWeek? carried}) {
  final spans = <(int, int)>[];
  final days = <DateTime>{};
  String? week;
  bool free(Match m) => !spans.any((t) => m.start < t.$2 && t.$1 < m.end);
  DateTime plus(int n) => DateTime(today.year, today.month, today.day + n);

  for (final (re, n) in [(_dayAfter, 2), (_today, 0), (_tomorrow, 1)]) {
    for (final m in re.allMatches(low)) {
      if (!free(m)) continue;
      spans.add((m.start, m.end));
      days.add(plus(n));
    }
  }
  var nextWeek = false, thisWeek = false, weekend = false;
  for (final (re, next, end) in [
    (_nextWeekend, true, true),
    (_thisWeekend, false, true),
    (_thisWeek, false, false),
    (_nextWeek, true, false),
  ]) {
    for (final m in re.allMatches(low)) {
      if (!free(m)) continue;
      spans.add((m.start, m.end));
      if (next) {
        nextWeek = true;
      } else {
        thisWeek = true;
      }
      weekend = weekend || end;
    }
  }
  final weekdays = <int>{};
  var nextNamed = false;
  for (final m in _weekday.allMatches(low)) {
    if (!free(m)) continue;
    final wd = _weekdayOf(m.group(0)!);
    if (wd == null) continue;
    spans.add((m.start, m.end));
    weekdays.add(wd);
    if (_nextNamedAt.hasMatch(m.group(0)!)) nextNamed = true;
  }
  // A date, a month or a year the forward words do not read: asked.
  if (_otherDate.hasMatch(low)) {
    return TaskDayReading(spans: [...spans, ...taskOtherDates(low)], ask: true);
  }
  if (thisWeek && nextWeek) return TaskDayReading(spans: spans, ask: true);
  // "Next week: gym on Monday, dentist on Wednesday": a weekday of a later
  // part keeps the week an earlier part named. Nothing else is carried.
  if (weekdays.isNotEmpty && !thisWeek && !nextWeek && !nextNamed) {
    nextWeek = carried == TaskWeek.next;
    thisWeek = carried == TaskWeek.current;
  }
  final monday = plus(1 - today.weekday);
  if (weekdays.isNotEmpty) {
    if (weekend) return TaskDayReading(spans: spans, ask: true);
    for (final wd in weekdays) {
      if (nextWeek || nextNamed) {
        days.add(DateTime(monday.year, monday.month, monday.day + 7 + wd - 1));
      } else if (thisWeek) {
        days.add(DateTime(monday.year, monday.month, monday.day + wd - 1));
      } else {
        days.add(plus((wd - today.weekday) % 7));
      }
    }
  } else if (thisWeek || nextWeek) {
    // A week (or its weekend): due on its last day, Sunday.
    final d = thisWeek ? today : plus(7);
    days.add(_sundayOf(d));
    week = taskWeekOf(d);
  }
  if (days.length > 1) return TaskDayReading(spans: spans, ask: true);
  return TaskDayReading(
    date: days.isEmpty ? null : days.first,
    week: week,
    spans: spans,
  );
}

// --- reading one part ------------------------------------------------------

/// What the rule path reads in one part.
class TaskReading {
  const TaskReading({
    required this.state,
    required this.stateSpan,
    required this.title,
    required this.titleSpan,
    this.day = const TaskDayReading(),
    this.doneVerbs = const [],
  });
  final TaskState state;

  /// The completion words of a done reading (folded; "done" for a mark).
  final List<String> doneVerbs;

  /// The words that say open or done: the verb, the modal, the mark.
  final (int, int) stateSpan;

  /// The task's words, the day words and completion verbs between them left
  /// out ("raporu yarın yaz" -> "raporu yaz").
  final String title;

  /// From the first to the last word of [title] in the part.
  final (int, int) titleSpan;

  /// Forward day words (open tasks only).
  final TaskDayReading day;
}

/// Reads [text] (one part) routed as [route], written on [today], in
/// [language]. Null: no task of the person in these words. [dayPhrase]: day
/// words the record day reader found ("dün"), never part of a title; one an
/// open task's forward words do not hold makes its day asked.
TaskReading? readTask(
  String text,
  MessageRoute route,
  DateTime today, {
  String language = 'en',
  String dayPhrase = '',
  TaskWeek? carriedWeek,
}) {
  if (route != MessageRoute.plan && route != MessageRoute.record) return null;
  final low = taskLower(text, tr: language == 'tr');
  if (_notMine.hasMatch(low)) return null;
  if (language == 'tr' && _trIf.hasMatch(low)) return null;
  if (language == 'de' && _deThat.hasMatch(low)) return null;
  if (_negated(low, language) || _stateOnly(low, language)) return null;
  final day = readTaskDay(low, today, carried: carriedWeek);
  final phrase = <(int, int)>[];
  for (final w in dayPhrase.split(' ')) {
    if (w.isEmpty) continue;
    final lw = taskLower(w, tr: language == 'tr');
    for (var at = low.indexOf(lw); at >= 0; at = low.indexOf(lw, at + 1)) {
      phrase.add((at, at + lw.length));
    }
  }
  // Done: only on the record route, only the person's own completion.
  final done = route == MessageRoute.record ? _done(low, language) : null;
  if (done != null) {
    if (taskMeasure.hasMatch(low)) return null;
    final cut = [...done.cut, ...day.spans, ...phrase];
    final t = _titleOf(text, low, cut);
    if (t == null) return null;
    return TaskReading(
      state: TaskState.done,
      stateSpan: done.at,
      title: t.$1,
      titleSpan: (t.$2, t.$3),
      doneVerbs: _doneMark.hasMatch(low)
          ? const ['done']
          : [
              for (final (a, e) in done.cut)
                for (final w in _words(low.substring(a, e)))
                  if (_genericDone.contains(w.$3) ||
                      _doneVerbs.contains(w.$3) ||
                      _doneEn.contains(w.$3) ||
                      _doneDe.contains(w.$3))
                    w.$3,
            ],
    );
  }
  if (_past(low, language)) return null;
  final open = _openSign(low, day.spans, language, route);
  if (open == null) return null;
  // A day word of the record reader outside the forward words: asked.
  final unread = phrase.any(
    (p) => !day.spans.any((s) => s.$1 <= p.$1 && p.$2 <= s.$2),
  );
  final t = _titleOf(text, low, [...open.cut, ...day.spans]);
  if (t == null) return null;
  return TaskReading(
    state: TaskState.open,
    stateSpan: open.at,
    title: t.$1,
    titleSpan: (t.$2, t.$3),
    day: unread
        ? TaskDayReading(spans: day.spans, ask: true, week: day.week)
        : day,
  );
}

typedef _Sign = ({(int, int) at, List<(int, int)> cut});

List<(int, int, String)> _words(String low) => [
  for (final m in _token.allMatches(low)) (m.start, m.end, _fold(m.group(0)!)),
];

/// The person's own completion: a done mark, or a first-person completion
/// verb of the part's language.
_Sign? _done(String low, String language) {
  final mark = _doneMark.firstMatch(low);
  if (mark != null) {
    return (at: (mark.start, mark.end), cut: [(mark.start, mark.end)]);
  }
  final words = _words(low);
  final cut = <(int, int)>[];
  if (language == 'en') {
    // "I (have) finished ...", "I'm done with ...".
    final i = RegExp(
      r"(?<![\p{L}])(?:i(?:'ve|\s+have)?\s+(?:just\s+|finally\s+|already\s+)*"
      r"(\p{L}+)|(?:i'm|i am)\s+done\s+with)(?![\p{L}])",
      unicode: true,
    );
    for (final m in i.allMatches(low)) {
      final v = m.group(1);
      if (v == null || _doneEn.contains(v)) {
        cut.add((m.start, m.end));
        // "ticked off", "checked off".
        final off = RegExp(
          r'^\s+off(?![\p{L}])',
          unicode: true,
        ).firstMatch(low.substring(m.end));
        if (off != null) cut.add((m.end, m.end + off.end));
      }
    }
    // A second verb joined by "and" ("finished and sent the report").
    for (final (a, e, f) in words) {
      if (_doneEn.contains(f) && cut.isNotEmpty) cut.add((a, e));
    }
  } else if (language == 'de') {
    final ich = RegExp(
      r'(?<![\p{L}])ich\s+habe\s',
      unicode: true,
    ).firstMatch(low);
    if (ich == null) return null;
    final verbs = [
      for (final w in words)
        if (_doneDe.contains(w.$3)) (w.$1, w.$2),
    ];
    if (verbs.isEmpty) return null;
    cut
      ..add((ich.start, ich.end))
      ..addAll(verbs);
  } else {
    for (final (a, e, f) in words) {
      if (_doneVerbs.contains(f)) cut.add((a, e));
    }
    // "teslim" alone is no verb: only with "ettim".
    cut.removeWhere(
      (c) =>
          _fold(low.substring(c.$1, c.$2)) == 'teslim' &&
          !words.any((w) => w.$1 > c.$2 && w.$3 == 'ettim'),
    );
  }
  if (cut.isEmpty) return null;
  return (at: cut.first, cut: cut);
}

/// The person's own to-do: a list mark, a modal of the person, or an order.
_Sign? _openSign(
  String low,
  List<(int, int)> days,
  String language,
  MessageRoute route,
) {
  final mark = _openMark.firstMatch(low);
  if (mark != null) {
    return (at: (mark.start, mark.end), cut: [(mark.start, mark.end)]);
  }
  // The clause without its day words, places kept.
  final b = low.split('');
  for (final (a, e) in days) {
    for (var i = a; i < e; i++) {
      b[i] = ' ';
    }
  }
  final clause = b.join();
  final words = _words(clause);
  if (words.isEmpty) return null;
  final lead = RegExp(r'^\s*').firstMatch(clause)!.end;
  for (final re in [
    _enModal,
    if (language == 'de') _deModal,
    if (language == 'es') _esModal,
  ]) {
    final m = re.matchAsPrefix(clause);
    if (m != null) return (at: (lead, m.end), cut: const []);
  }
  if (language == 'tr' || language != 'en' && language != 'de') {
    // Turkish: the last word is an order, "-acağım", "-malıyım", or
    // "-mam lazım".
    final (a, e, f) = words.last;
    if (_orderVerbs.contains(f) ||
        _trFuture.hasMatch(f) ||
        _trMust.hasMatch(f)) {
      return (at: (a, e), cut: const []);
    }
    if (_trNeed.contains(f) &&
        words.length >= 2 &&
        _trNeedStem.hasMatch(words[words.length - 2].$3)) {
      return (at: (words[words.length - 2].$1, e), cut: const []);
    }
  }
  // English: the clause begins with an order ("call mom"), after a joining
  // word or a plan heading ("or", "plan for").
  final (a, e, f) = words.firstWhere(
    (w) => !_skipFirst.contains(w.$3),
    orElse: () => words.first,
  );
  // "Order arrived", "Read two chapters today": a word that is also a
  // noun or a past form is an order only on the plan route.
  if (_orderVerbs.contains(f) &&
      language != 'tr' &&
      (route == MessageRoute.plan || !_nounVerbs.contains(f))) {
    return (at: (a, e), cut: const []);
  }
  if (language == 'de') {
    // "Morgen den Bericht schreiben": an infinitive at the end, no subject.
    const subject = {
      'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'man', 'wird', //
      'werden', 'ist', 'sind', 'hat', 'haben', 'war',
    };
    final last = words.last;
    if (last.$3.endsWith('en') && !words.any((w) => subject.contains(w.$3))) {
      return (at: (last.$1, last.$2), cut: const []);
    }
  }
  if (language == 'es' && RegExp(r'(?:ar|er|ir)$').hasMatch(f)) {
    return (at: (a, e), cut: const []);
  }
  return null;
}

String _masked(String low, List<(int, int)> spans) {
  final b = low.split('');
  for (final (a, e) in spans) {
    for (var i = a; i < e; i++) {
      b[i] = ' ';
    }
  }
  return b.join();
}

/// The title: the words left when the cut spans are out, from the first to
/// the last one left; the cut words between them left out of the value.
(String, int, int)? _titleOf(String text, String low, List<(int, int)> cut) {
  final masked = _masked(low, cut);
  var a = 0, e = masked.length;
  for (var guard = 0; guard < 6; guard++) {
    final before = (a, e);
    final rest = masked.substring(a, e);
    final p = RegExp(r"^[\s,.;:!?\-–']+").firstMatch(rest);
    if (p != null) a += p.end;
    final lead = _leadIn.firstMatch(masked.substring(a, e));
    if (lead != null) a += lead.end;
    final t = RegExp(r'[\s,.;:!?\-–]+$').firstMatch(masked.substring(a, e));
    if (t != null) e = a + t.start;
    final w = _tailWords.firstMatch(masked.substring(a, e));
    if (w != null) e = a + w.start;
    if ((a, e) == before) break;
  }
  if (a >= e) return null;
  final kept = StringBuffer();
  for (var i = a; i < e; i++) {
    kept.write(masked[i] == ' ' && low[i] != ' ' ? ' ' : text[i]);
  }
  final value = kept
      .toString()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(_edgePunct, '')
      .trim();
  if (!_letter.hasMatch(value) || taskWords(value).isEmpty) return null;
  return (value, a, e);
}
