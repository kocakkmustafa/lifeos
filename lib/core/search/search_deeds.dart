/// L2-105 — a question about what a person did ("what did I study
/// yesterday"), asked only where nothing else answered it.
///
/// The forms are a closed list ([kDeeds]): every word the question asks for
/// ([questionTerms]) is a word of one kind of deed. A word of anything else
/// ("when did I walk the dog") leaves the question as it was, silent. So an
/// answer found without this list is never changed by it.
///
/// Nothing here is shown: these are words a person types.
library;

import 'package:lifeos/core/search/search_letters.dart';

/// One kind of deed as a language asks about it.
class Deed {
  Deed(
    String verbs, {
    String counts = '',
    String names = '',
    this.metrics = const [],
  }) : verbs = _words(verbs),
       counts = _words(counts),
       names = _words(names);

  /// The words that name the deed; a question holds at least one.
  final Set<String> verbs;

  /// The words that may stand beside them: how it is counted.
  final Set<String> counts;

  /// Words a record of the deed is called by.
  final Set<String> names;

  /// Stored metrics whose records are the deed, whatever they are called.
  final List<String> metrics;

  /// Whether [terms] ask about this deed and about nothing else.
  bool asks(List<String> terms) =>
      terms.any(verbs.contains) &&
      terms.every((t) => verbs.contains(t) || counts.contains(t));

  static Set<String> _words(String list) => {
    for (final w in list.split(' '))
      if (w.isNotEmpty) plainLetters(w),
  };
}

/// The words of [terms] without those of a verb of eating that the other
/// lists do not hold ("çorbayı yemiş miydim"), or null when there is none or
/// nothing else is named.
List<String>? termsWithoutEating(List<String> terms, String? language) {
  final verbs = _moreEating[_code(language)];
  if (verbs == null) return null;
  final rest = [
    for (final t in terms)
      if (!verbs.contains(t)) t,
  ];
  return rest.isEmpty || rest.length == terms.length ? null : rest;
}

/// The deed [terms] ask about in [language] (a tag), or null.
Deed? deedAsked(List<String> terms, String? language) {
  for (final deed in kDeeds[_code(language)] ?? const <Deed>[]) {
    if (deed.asks(terms)) return deed;
  }
  return null;
}

String _code(String? language) =>
    language?.split(RegExp('[-_]')).first.toLowerCase() ?? '';

final Map<String, Set<String>> _moreEating = {
  'tr': {
    for (final w in 'yemiş yemişim yemişiz miydim mıydım'.split(' '))
      plainLetters(w),
  },
};

const List<String> _steps = ['steps'];
const List<String> _eaten = ['calories'];
const List<String> _studied = ['study', 'study_minutes'];
const List<String> _ran = ['cardio_minutes'];

final Map<String, List<Deed>> kDeeds = {
  'tr': [
    Deed('adım attım attık yürüdüm yürüdük', counts: 'adım', metrics: _steps),
    Deed(
      'yedim yedik yemişim',
      names: 'kahvaltı yemeği yemekte',
      metrics: _eaten,
    ),
    Deed('çalıştım çalıştık', metrics: _studied),
    Deed('koştum koştuk', names: 'koşu', metrics: _ran),
    Deed('meditasyon', counts: 'dakika', names: 'meditasyon'),
    Deed('okudum okuduk', counts: 'sayfa', names: 'okudum'),
    Deed('tansiyonum', counts: 'kaçtı', names: 'tansiyon'),
  ],
  'en': [
    Deed('walk walked', counts: 'steps', metrics: _steps),
    Deed('eat ate eaten', names: 'breakfast lunch dinner', metrics: _eaten),
    Deed('study studied', metrics: _studied),
    Deed('run ran', names: 'run', metrics: _ran),
    Deed('meditate meditated', counts: 'minutes', names: 'meditation'),
    Deed('read', counts: 'pages', names: 'read reading'),
  ],
  'de': [
    Deed('schritte gegangen', counts: 'schritte', metrics: _steps),
    Deed(
      'gegessen',
      names: 'frühstück mittagessen abendessen',
      metrics: _eaten,
    ),
    Deed('gelernt studiert', metrics: _studied),
    Deed('gelaufen gejoggt', names: 'lauf', metrics: _ran),
    Deed('meditiert', counts: 'minuten', names: 'meditation'),
    Deed('gelesen', counts: 'seiten', names: 'gelesen'),
  ],
  'es': [
    Deed('caminé andado caminado', counts: 'pasos', metrics: _steps),
    Deed(
      'comí comido',
      names: 'desayuno almuerzo comida cena',
      metrics: _eaten,
    ),
    Deed('estudié estudiado', metrics: _studied),
    Deed('corrí corrido', names: 'carrera', metrics: _ran),
    Deed('medité meditado', counts: 'minutos', names: 'meditación'),
    Deed('leí leído', counts: 'páginas', names: 'leí lectura'),
  ],
  'fr': [
    Deed('marché', counts: 'pas', metrics: _steps),
    Deed('mangé', names: 'déjeuner dîner', metrics: _eaten),
    Deed('étudié', metrics: _studied),
    Deed('couru', names: 'course', metrics: _ran),
    Deed('médité', counts: 'minutes', names: 'méditation'),
    Deed('lu lues', counts: 'pages', names: 'lu lecture'),
  ],
  'it': [
    Deed('passi camminato', counts: 'passi', metrics: _steps),
    Deed('mangiato', names: 'colazione pranzo cena', metrics: _eaten),
    Deed('studiato', metrics: _studied),
    Deed('corso', names: 'corsa', metrics: _ran),
    Deed('meditato', counts: 'minuti', names: 'meditazione'),
    Deed('letto', counts: 'pagine', names: 'letto lettura'),
  ],
  'pt': [
    Deed('andei caminhei', counts: 'passos', metrics: _steps),
    Deed('comi', names: 'café almoço jantar', metrics: _eaten),
    Deed('estudei', metrics: _studied),
    Deed('corri', names: 'corrida', metrics: _ran),
    Deed('meditei', counts: 'minutos', names: 'meditação'),
    Deed('li', counts: 'páginas', names: 'li leitura'),
  ],
  'pl': [
    Deed('kroków przeszedłem przeszłam', counts: 'kroków', metrics: _steps),
    Deed('jadłem jadłam', names: 'śniadanie obiad kolacja', metrics: _eaten),
    Deed('uczyłem uczyłam', counts: 'czego', metrics: _studied),
    Deed('biegałem biegałam', names: 'bieg', metrics: _ran),
    Deed('medytowałem medytowałam', counts: 'minut', names: 'medytacja'),
    Deed(
      'czytałem czytałam przeczytałem przeczytałam',
      counts: 'stron',
      names: 'czytałem',
    ),
  ],
  'id': [
    Deed('langkah berjalan', counts: 'langkah', metrics: _steps),
    Deed('makan', names: 'sarapan', metrics: _eaten),
    Deed('belajar', metrics: _studied),
    Deed('lari berlari', names: 'lari', metrics: _ran),
    Deed('meditasi', counts: 'menit', names: 'meditasi'),
    Deed('baca membaca', counts: 'halaman', names: 'baca'),
  ],
  'ar': [
    Deed('خطوة مشيت', counts: 'خطوة', metrics: _steps),
    Deed('أكلت', names: 'الفطور الغداء العشاء', metrics: _eaten),
    Deed('درست', metrics: _studied),
    Deed('ركضت جريت', names: 'جري', metrics: _ran),
    Deed('تأملت', counts: 'دقيقة', names: 'تأمل'),
    Deed('قرأت', counts: 'صفحة', names: 'قرأت'),
    Deed('ضغط', counts: 'دمي', names: 'ضغط'),
  ],
  'hi': [
    Deed('कदम चला चली', counts: 'कदम', metrics: _steps),
    Deed('खाया', names: 'नाश्ता', metrics: _eaten),
    Deed('पढ़ाई', metrics: _studied),
    Deed('दौड़ा दौड़ी', names: 'दौड़', metrics: _ran),
    Deed('ध्यान', counts: 'मिनट', names: 'ध्यान'),
    Deed('पढ़े पढ़ी', counts: 'पन्ने', names: 'पढ़ी'),
  ],
  'ko': [
    Deed('걸음 걸었어', counts: '걸음', metrics: _steps),
    Deed('먹었어', names: '아침 점심 저녁', metrics: _eaten),
    Deed('공부했어', metrics: _studied),
    Deed('달렸어 뛰었어', names: '달리기', metrics: _ran),
    Deed('명상했어', counts: '분', names: '명상'),
    Deed('읽었어', counts: '쪽', names: '읽었음 읽음 독서'),
  ],
  'ja': [
    Deed('歩歩 歩数', metrics: _steps),
    Deed('食', names: '朝食 昼食 夕食', metrics: _eaten),
    Deed('勉強', metrics: _studied),
    Deed('走', names: 'ランニング', metrics: _ran),
    Deed('分瞑想 瞑想', names: '瞑想'),
    Deed('読', counts: 'ページ', names: '読'),
  ],
  'zh': [
    Deed('走 步', counts: '步', metrics: _steps),
    Deed('吃', names: '早饭 午饭 晚饭 早餐 午餐 晚餐', metrics: _eaten),
    Deed('学 学习', metrics: _studied),
    Deed('跑 跑步', names: '跑步', metrics: _ran),
    Deed('冥想', counts: '分钟', names: '冥想'),
    Deed('读', counts: '页', names: '读'),
  ],
};
