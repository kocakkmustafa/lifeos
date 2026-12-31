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
  }) : verbs = _words(verbs),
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

  /// Words a record of the deed is called by.
  final Set<String> names;

  /// Stored metrics whose records are the deed, whatever they are called.
  final List<String> metrics;

  /// Ref prefixes of the lists whose records are the deed.
  final List<String> lists;

  /// The one list whose records may be called by [names]; null: any logged
  /// value.
  final String? namedIn;

  /// Whether [terms] ask about this deed and about nothing else.
  bool asks(List<String> terms) =>
      terms.any(verbs.contains) &&
      (needs.isEmpty || terms.any(needs.contains)) &&
      terms.every((t) => verbs.contains(t) || counts.contains(t));

  /// Whether [hit], found by one of [names], is a record of this deed: a
  /// value logged under that whole word.
  bool holds(SearchHit hit) {
    final list = namedIn;
    if (list != null ? !hit.ref.startsWith(list) : !isLogged(hit)) return false;
    final words = plainLetters(hit.body).split(_between).toSet();
    return names.any(words.contains);
  }

  static Set<String> _words(String list) => {
    for (final w in list.split(' '))
      if (w.isNotEmpty) plainLetters(w),
  };
}

final RegExp _between = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// A value a person logged: a measurement that is no item of a list of things
/// or plans (a medicine, a stock item, a training plan).
bool isLogged(SearchHit hit) =>
    hit.kind == kKindMeasurement &&
    !hit.ref.startsWith(kBoughtRefPrefix) &&
    (!hit.ref.startsWith('box:') || _loggedLists.any(hit.ref.startsWith));

const List<String> _loggedLists = [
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
Deed? deedAsked(List<String> terms, String? language) {
  for (final deed in kDeeds[_code(language)] ?? const <Deed>[]) {
    if (deed.asks(terms)) return deed;
  }
  return null;
}

String _code(String? language) =>
    language?.split(RegExp('[-_]')).first.toLowerCase() ?? '';

const List<String> _steps = ['steps'];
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
    Deed('yürüdüm yürüdük', metrics: _steps),
    Deed('attım attık', needs: 'adım', metrics: _steps),
    _ate('yedim yedik yemişim'),
    _ran('koştum koştuk', 'koşu'),
    Deed('meditasyon', needs: 'dakika', names: 'meditasyon'),
    Deed('okudum okuduk', needs: 'sayfa', names: 'okudum okuma'),
  ],
  'en': [
    Deed('walk walked', counts: 'steps', metrics: _steps),
    _ate('eat ate eaten'),
    Deed('study studied', metrics: _studied),
    _ran('run ran', 'run running'),
    Deed('meditate meditated', needs: 'minutes', names: 'meditation'),
    Deed('read', needs: 'pages', names: 'read reading'),
  ],
  'de': [
    Deed('schritte', metrics: _steps),
    _ate('gegessen'),
    Deed('gelernt studiert', metrics: _studied),
    Deed('meditiert', needs: 'minuten', names: 'meditation'),
    Deed('gelesen', needs: 'seiten', names: 'gelesen'),
  ],
  'es': [
    Deed('caminé caminado', counts: 'pasos', metrics: _steps),
    _ate('comí comido'),
    Deed('estudié estudiado', metrics: _studied),
    _ran('corrí corrido', 'carrera correr'),
    Deed('medité meditado', needs: 'minutos', names: 'meditación'),
    Deed('leí leído', needs: 'páginas', names: 'leí lectura'),
  ],
  'fr': [
    Deed('marché', needs: 'pas', metrics: _steps),
    _ate('mangé'),
    Deed('étudié', metrics: _studied),
    _ran('couru', 'course'),
    Deed('médité', needs: 'minutes', names: 'méditation'),
    Deed('lu lues', needs: 'pages', names: 'lu lecture'),
  ],
  'it': [
    Deed('passi camminato', counts: 'passi', metrics: _steps),
    _ate('mangiato'),
    Deed('studiato', metrics: _studied),
    Deed('meditato', needs: 'minuti', names: 'meditazione'),
    Deed('letto', needs: 'pagine', names: 'letto lettura'),
  ],
  'pt': [
    Deed('caminhei', counts: 'passos', metrics: _steps),
    Deed('andei', needs: 'passos', metrics: _steps),
    _ate('comi'),
    Deed('estudei', metrics: _studied),
    _ran('corri', 'corrida'),
    Deed('meditei', needs: 'minutos', names: 'meditação'),
    Deed('li', needs: 'páginas', names: 'li leitura'),
  ],
  'pl': [
    Deed('kroków przeszedłem przeszłam', counts: 'kroków', metrics: _steps),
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
    Deed('berjalan', needs: 'langkah', metrics: _steps),
    _ate('makan'),
    Deed('belajar', metrics: _studied),
    _ran('berlari', 'lari'),
    Deed('meditasi', needs: 'menit', names: 'meditasi'),
    Deed('baca membaca', needs: 'halaman', names: 'baca membaca'),
  ],
  'ar': [
    Deed('مشيت', counts: 'خطوة', metrics: _steps),
    _ate('أكلت'),
    Deed('درست', metrics: _studied),
    _ran('ركضت', 'جري ركض'),
    Deed('تأملت', needs: 'دقيقة', names: 'تأمل'),
    Deed('قرأت', needs: 'صفحة', names: 'قرأت قراءة'),
  ],
  'hi': [
    Deed('चला चली', needs: 'कदम', metrics: _steps),
    _ate('खाया'),
    Deed('पढ़ाई', metrics: _studied),
    _ran('दौड़ा दौड़ी', 'दौड़'),
    Deed('ध्यान', needs: 'मिनट', names: 'ध्यान'),
    Deed('पढ़े पढ़ी', needs: 'पन्ने', names: 'पढ़ी पढ़े'),
  ],
  'ko': [
    Deed('걸었어', needs: '걸음', metrics: _steps),
    _ate('먹었어'),
    Deed('공부했어', metrics: _studied),
    _ran('달렸어 뛰었어', '달리기'),
    Deed('명상했어', needs: '분', names: '명상'),
    Deed('읽었어', needs: '쪽', names: '읽었음 읽음 독서'),
  ],
  'ja': [
    Deed('歩歩 歩数', metrics: _steps),
    _ate('食'),
    Deed('勉強', metrics: _studied),
  ],
  'zh': [
    Deed('走', needs: '步', metrics: _steps),
    _ate('吃'),
    Deed('学习', metrics: _studied),
  ],
};
