/// L2-105 — a question about what a person did ("what did I study
/// yesterday"), asked only where nothing else answered it. No answer is
/// better than a wrong one:
///
/// * the forms are a closed list ([kDeeds]): every word the question asks for
///   ([questionTerms]) belongs to one kind of deed, and a word with another
///   meaning alone never does;
/// * the answer comes only from records of that kind ([Deed.holds]): a stored
///   metric, the records of meals, or a logged value that holds the deed's
///   own word as a whole word. A word that only begins alike is no answer.
///
/// Left without an answer: a blood pressure asked as tr "kaçtı"; tr and zh
/// words that mean both work and study ("çalıştım", "学") alone; a run in de,
/// it, ja and zh; meditation and reading in ja and zh.
///
/// Nothing here is shown: these are words a person types.
library;

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

/// One kind of deed as a language asks about it.
class Deed {
  Deed(
    String verbs, {
    String counts = '',
    String needs = '',
    String names = '',
    this.metrics = const [],
    this.lists = const [],
    this.namedIn,
    List<String> asked = const [],
  }) : asked = [for (final p in asked) plainLetters(p)],
       verbs = _words(verbs),
       counts = _words('$counts $needs'),
       needs = _words(needs),
       names = _words(names);

  /// The words that name the deed; a question holds at least one.
  final Set<String> verbs;

  /// The words that may stand beside them: how it is counted.
  final Set<String> counts;

  /// The words one of which must stand beside the verb: alone it means
  /// other things too.
  final Set<String> needs;

  /// The phrases one of which the question must say, word for word ("how
  /// many steps"); empty: the words are enough.
  final List<String> asked;

  /// Words a record of the deed is called by.
  final Set<String> names;

  /// Stored metrics whose records are the deed, whatever they are called.
  final List<String> metrics;

  /// Ref prefixes of the lists whose records are the deed.
  final List<String> lists;

  /// The one list whose records may be called by [names]; null: any logged
  /// value.
  final String? namedIn;

  /// Whether [terms], the words of [text], ask about this deed and about
  /// nothing else.
  bool asks(String text, List<String> terms) =>
      terms.any(verbs.contains) &&
      (needs.isEmpty || terms.any(needs.contains)) &&
      terms.every((t) => verbs.contains(t) || counts.contains(t)) &&
      (asked.isEmpty || _says(text, asked));

  /// Whether [hit], found by one of [names], is a record of this deed: a
  /// value logged under that whole word.
  bool holds(SearchHit hit) {
    final list = namedIn;
    if (list != null ? !hit.ref.startsWith(list) : !isLogged(hit)) return false;
    // By what it is called, not by a note about it.
    final words = {
      for (final part in hit.parts)
        if (part.field == 'title' || part.field == 'name')
          ...plainLetters(part.value).split(_between),
    };
    return names.any(words.contains);
  }

  static Set<String> _words(String list) => {
    for (final w in list.split(' '))
      if (w.isNotEmpty) plainLetters(w),
  };
}

final RegExp _between = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Whether [text] says one of [phrases]: as whole words, or anywhere in a
/// language written without spaces.
bool _says(String text, List<String> phrases) {
  final plain = plainLetters(text);
  final spaced = ' ${plain.split(_between).join(' ')} ';
  return phrases.any(
    (p) =>
        isUnspaced(p.runes.first) ? plain.contains(p) : spaced.contains(' $p '),
  );
}

/// A value a person logged: one of a list of logged values, or a measurement
/// that is no item of a list of things or plans (a medicine, a stock item, a
/// training plan).
bool isLogged(SearchHit hit) =>
    kLoggedLists.any(hit.ref.startsWith) ||
    hit.kind == kKindMeasurement &&
        !hit.ref.startsWith(kBoughtRefPrefix) &&
        !hit.ref.startsWith('box:');

/// The lists of the older stores whose entries say what was done.
const List<String> kLoggedLists = [
  'box:habitLog:',
  'box:lifestyle:',
  'box:nutrition:',
  'box:cardio:',
];

/// Whether [text] asks "yemiş miydim", or says "yemişim": "yemiş" alone is
/// also a nut.
final RegExp _ateTr = RegExp(
  r'(?<![a-z])(?:yemis miydim|yemisim|yemisiz)(?![a-z])',
);

/// The words of [terms] without those of [text]'s form of eating the other
/// lists do not hold ("çorbayı yemiş miydim"), or null when it has none or
/// names nothing else.
List<String>? termsWithoutEating(
  String text,
  List<String> terms,
  String? language,
) {
  if (_code(language) != 'tr' || !_ateTr.hasMatch(plainLetters(text))) {
    return null;
  }
  final verbs = {
    for (final w in 'yemiş yemişim yemişiz miydim'.split(' ')) plainLetters(w),
  };
  final rest = [
    for (final t in terms)
      if (!verbs.contains(t)) t,
  ];
  return rest.isEmpty ? null : rest;
}

/// Whether [hit] holds every one of [things] as a whole word, in the form
/// typed or without its Turkish case ending.
bool holdsWhole(SearchHit hit, List<String> things) {
  final words = plainLetters(hit.body).split(_between).toSet();
  return things.every(
    (t) =>
        words.contains(t) ||
        _caseEndings.any(
          (e) =>
              t.endsWith(e) &&
              words.contains(t.substring(0, t.length - e.length)),
        ),
  );
}

const List<String> _caseEndings = ['i', 'u', 'yi', 'yu', 'ni', 'nu'];

/// The deed [terms] ask about in [language] (a tag), or null.
Deed? deedAsked(String text, List<String> terms, String? language) {
  for (final deed in kDeeds[_code(language)] ?? const <Deed>[]) {
    if (deed.asks(text, terms)) return deed;
  }
  return null;
}

String _code(String? language) =>
    language?.split(RegExp('[-_]')).first.toLowerCase() ?? '';

/// The steps are asked only with "how many steps": every verb of walking has
/// other meanings ("did not work", "what I went through"). [counts] are the
/// words of such a phrase that stay beside them ("nombre de pas").
Deed _walked(String words, List<String> asked, {String counts = ''}) =>
    Deed(words, asked: asked, counts: counts, metrics: const ['steps']);

const List<String> _studied = ['study', 'study_minutes'];

Deed _ate(String verbs) => Deed(
  verbs,
  metrics: const ['calories'],
  lists: const ['box:nutrition:', 'archive:meal:'],
);

Deed _ran(String verbs, String names) =>
    Deed(verbs, names: names, namedIn: 'box:cardio:');

final Map<String, List<Deed>> kDeeds = {
  'tr': [
    _walked('adım attım attık yürüdüm yürüdük', ['kaç adım', 'ne kadar adım']),
    _ate('yedim yedik yemişim'),
    _ran('koştum koştuk', 'koşu'),
    Deed('meditasyon', needs: 'dakika', names: 'meditasyon'),
    Deed('okudum okuduk', needs: 'sayfa', names: 'okudum okuma'),
  ],
  'en': [
    _walked('steps walk walked', ['how many steps']),
    _ate('eat ate eaten'),
    Deed('study studied', metrics: _studied),
    _ran('run ran', 'run running'),
    Deed('meditate meditated', needs: 'minutes', names: 'meditation'),
    Deed('read', needs: 'pages', names: 'read reading'),
  ],
  'de': [
    _walked('schritte', ['wie viele schritte']),
    _ate('gegessen'),
    Deed('gelernt studiert', metrics: _studied),
    Deed('meditiert', needs: 'minuten', names: 'meditation'),
    Deed('gelesen', needs: 'seiten', names: 'gelesen'),
  ],
  'es': [
    _walked('pasos caminé caminado', ['cuántos pasos']),
    _ate('comí comido'),
    Deed('estudié estudiado', metrics: _studied),
    _ran('corrí corrido', 'carrera correr'),
    Deed('medité meditado', needs: 'minutos', names: 'meditación'),
    Deed('leí leído', needs: 'páginas', names: 'leí lectura'),
  ],
  'fr': [
    _walked('pas marché', [
      'combien de pas',
      'nombre de pas',
    ], counts: 'nombre'),
    _ate('mangé'),
    Deed('étudié', metrics: _studied),
    _ran('couru', 'course'),
    Deed('médité', needs: 'minutes', names: 'méditation'),
    Deed('lu lues', needs: 'pages', names: 'lu lecture'),
  ],
  'it': [
    _walked('passi camminato', ['quanti passi']),
    _ate('mangiato'),
    Deed('studiato', metrics: _studied),
    Deed('meditato', needs: 'minuti', names: 'meditazione'),
    Deed('letto', needs: 'pagine', names: 'letto lettura'),
  ],
  'pt': [
    _walked('passos andei caminhei', ['quantos passos']),
    _ate('comi'),
    Deed('estudei', metrics: _studied),
    _ran('corri', 'corrida'),
    Deed('meditei', needs: 'minutos', names: 'meditação'),
    Deed('li', needs: 'páginas', names: 'li leitura'),
  ],
  'pl': [
    _walked('kroków przeszedłem przeszłam', ['ile kroków']),
    _ate('jadłem jadłam'),
    Deed('uczyłem uczyłam', counts: 'czego', metrics: _studied),
    _ran('biegałem biegałam', 'bieg bieganie'),
    Deed('medytowałem medytowałam', needs: 'minut', names: 'medytacja'),
    Deed(
      'czytałem czytałam przeczytałem przeczytałam',
      needs: 'stron',
      names: 'czytałem czytanie',
    ),
  ],
  'id': [
    _walked('langkah berjalan', ['berapa langkah']),
    _ate('makan'),
    Deed('belajar', metrics: _studied),
    _ran('berlari', 'lari'),
    Deed('meditasi', needs: 'menit', names: 'meditasi'),
    Deed('baca membaca', needs: 'halaman', names: 'baca membaca'),
  ],
  'ar': [
    _walked('خطوة مشيت', ['كم خطوة']),
    _ate('أكلت'),
    Deed('درست', metrics: _studied),
    _ran('ركضت', 'جري ركض'),
    Deed('تأملت', needs: 'دقيقة', names: 'تأمل'),
    Deed('قرأت', needs: 'صفحة', names: 'قرأت قراءة'),
  ],
  'hi': [
    _walked('कदम चला चली', ['कितने कदम']),
    _ate('खाया'),
    Deed('पढ़ाई', metrics: _studied),
    _ran('दौड़ा दौड़ी', 'दौड़'),
    Deed('ध्यान', needs: 'मिनट', names: 'ध्यान'),
    Deed('पढ़े पढ़ी', needs: 'पन्ने', names: 'पढ़ी पढ़े'),
  ],
  'ko': [
    _walked('걸음 걸었어', ['몇 걸음']),
    _ate('먹었어'),
    Deed('공부했어', metrics: _studied),
    _ran('달렸어 뛰었어', '달리기'),
    Deed('명상했어', needs: '분', names: '명상'),
    Deed('읽었어', needs: '쪽', names: '읽었음 읽음 독서'),
  ],
  'ja': [
    _walked('歩歩 歩数', ['何歩']),
    _ate('食'),
    Deed('勉強', metrics: _studied),
  ],
  'zh': [
    _walked('走 步', ['多少步']),
    _ate('吃'),
    Deed('学习', metrics: _studied),
  ],
};
