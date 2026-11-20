// LIFE-UI-10 — AI kapalıyken sohbetten YAŞAM TARZI kaydı (izlenen / okunan /
// oynanan / hobi), cihazda kural tabanlı. Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: ad UYDURULMAZ (yoksa sorulur); soru, gelecek, olumsuz, alışkanlık
// ("her gün kitap okurum"), başkasına ait ve geçmiş-gün ("geçen hafta")
// cümleleri kart üretmez; tek mesajda birden çok parça varsa HİÇBİRİ yazılmaz.
import 'package:lifeos/core/domain/lifestyle_activity.dart'
    show ActivityCategory, ActivityStatus;
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/chat/local_life_intent.dart'
    show lifeTextNegated, lifeTextOther;

class LifestyleCandidate {
  const LifestyleCandidate({
    required this.category,
    required this.title,
    required this.status,
    required this.raw,
    this.yesterday = false,
  });
  final ActivityCategory category;
  final String title;

  /// `completed` (izledim/okudum/oynadım) ya da `inProgress` (başladım/…yorum).
  final ActivityStatus status;
  final String raw;

  /// "dün / yesterday": tamamlanma günü dün.
  final bool yesterday;
}

class LocalLifestyleParse {
  const LocalLifestyleParse({
    this.candidates = const [],
    this.askTitle = false,
    this.mixed = const [],
  });
  final List<LifestyleCandidate> candidates;

  /// Eylem tanındı ama ad yok/okunamadı: sor, yazma.
  final bool askTitle;

  /// Tek mesajda birden çok parça: hiçbiri yazılmaz.
  final List<String> mixed;
  bool get recognized => candidates.isNotEmpty || askTitle || mixed.isNotEmpty;
}

class _Verb {
  const _Verb(this.category, this.status, this.re);
  final ActivityCategory category;
  final ActivityStatus status;
  final RegExp re;
}

const _en =
    r"\b(?:i|we|ive|i've)\s+(?:(?:just|finally|also|recently|already)\s+)?";
const _enProg =
    r"\b(?:i am|i'?m|im|we are|we'?re)\s+(?:(?:currently|now|still|just)\s+)?";

final _verbs = <_Verb>[
  _Verb(
    ActivityCategory.watch,
    ActivityStatus.completed,
    RegExp(
      r'\b(?:izledim|izledik|seyrettim|izlemeyi bitirdim)\b|'
      "$_en(?:watched|finished watching)\\b",
    ),
  ),
  _Verb(
    ActivityCategory.watch,
    ActivityStatus.inProgress,
    RegExp(
      r'\b(?:izliyorum|izliyoruz)\b|izlemeye (?:basladim|basladik|basliyorum|koyuldum)|'
      "$_enProg(?:watching)\\b|\\b(?:started|began|starting) watching\\b",
    ),
  ),
  _Verb(
    ActivityCategory.read,
    ActivityStatus.completed,
    RegExp(
      r'\b(?:okudum|okuduk|okumayi bitirdim)\b|'
      "$_en(?:read|finished reading)\\b",
    ),
  ),
  _Verb(
    ActivityCategory.read,
    ActivityStatus.inProgress,
    RegExp(
      r'\b(?:okuyorum|okuyoruz)\b|okumaya (?:basladim|basladik|basliyorum|koyuldum)|'
      "$_enProg(?:reading)\\b|\\b(?:started|began|starting) reading\\b",
    ),
  ),
  _Verb(
    ActivityCategory.play,
    ActivityStatus.completed,
    RegExp(
      r'\b(?:oynadim|oynadik|oynamayi bitirdim)\b|'
      "$_en(?:played|finished playing)\\b",
    ),
  ),
  _Verb(
    ActivityCategory.play,
    ActivityStatus.inProgress,
    RegExp(
      r'\b(?:oynuyorum|oynuyoruz)\b|oynamaya (?:basladim|basladik|basliyorum|koyuldum)|'
      "$_enProg(?:playing)\\b|\\b(?:started|began|starting) playing\\b",
    ),
  ),
];

final _hobby = RegExp(
  r'\bhobi\w*\s*(?:ekle\w*|olustur\w*|edindim)\b|\byeni\s+(?:bir\s+)?hobi\w*|'
  r'\bhobi\w*\s*[:\-]|\bhobim\b|'
  r'\b(?:add|new)\s+(?:a\s+)?(?:new\s+)?hobby\b|\bhobb(?:y|ies)\s*[:\-]|'
  r'\bmy (?:new )?hobby is\b',
);

/// Soru, gelecek, koşul, olumsuz/yok, alışkanlık, eşlik ("Ali ile"), geçmiş gün.
final _block = RegExp(
  r"\?|\b(?:yarin|gelecek|izleyecegim|okuyacagim|oynayacagim|yapacagim|will|"
  r"going to|gonna|tomorrow|if|eger|keske|wish|belki|maybe|yok|hic|never|"
  r"gecen|onceki|ago|ile|with|"
  r"her\s+(?:gun|hafta|ay|aksam|sabah|gece)|gunde|haftada|ayda|yilda|hep|genelde|"
  r"sik sik|bazen|her zaman|hafta sonlari|every|daily|weekly|always|usually|"
  r"often|sometimes|each|per day|a day|a week|a month)\b|"
  r"\blast (?:week|month|year|weekend)\b",
);

/// Okunan/izlenen/oynanan olmayan şeyler: kart çıkmaz (sağlık/yazışma sözü).
final _notTitle = RegExp(
  r'tahlil|sonuc|mesaj|mail|posta|rapor|haber|sozlesme|yorum|'
  r'\btest\w*|results?|messages?|emails?|reports?|\bnews\b|contract|\blabs?\b',
);

const _stop = <String>{
  // zaman
  'dun', 'bugun', 'bu', 'hafta', 'gece', 'aksam', 'sabah', 'ogleden', 'sonra',
  'az', 'once', 'yesterday', 'today', 'this', 'week', 'night', 'last',
  'morning', 'evening', 'afternoon', 'weekend', 'just', 'now', 'currently',
  'still', 'recently', 'also', 'already', 'finally', 'nihayet', 'sonunda',
  'yine', 'tekrar', 'again', 'simdi', 'su', 'an', 'ya', 'da', 'de', 'ki',
  'ilk', 'kez', 'defa', 'kere', 'o', 'sey',
  // fiiller
  'izledim', 'izledik', 'izliyorum', 'izliyoruz', 'seyrettim', 'izlemeye',
  'izlemeyi', 'basladim', 'basladik', 'basliyorum', 'koyuldum', 'bitirdim',
  'okudum', 'okuduk', 'okuyorum', 'okuyoruz', 'okumaya', 'okumayi', 'oynadim',
  'oynadik', 'oynuyorum', 'oynuyoruz', 'oynamaya', 'oynamayi', 'watched',
  'watching', 'read', 'reading', 'played', 'playing', 'started', 'began',
  'starting', 'finished', 'finish', 'start',
  // özne/yardımcı
  'ben', 'i', "i'm", "i've", "we're", "we've", 'im', 'ive', 'we', 'am', 'are',
  'bir',
  // değerlendirme sözcüğü (ad değil)
  'cok', 'guzel', 'harika', 'iyi', 'kotu', 'sikici', 'super', 'muhtesem',
  'ilginc', 'very', 'great', 'good', 'bad', 'amazing', 'nice', 'awesome',
  'boring', 'really', 'so', 'quite', 'fantastic', 'wonderful', 'interesting',
  'adli', 'isimli', 'named', 'called', 'titled',
};

/// Hobi tetikleyicileri (yalnız hobi cümlesinde atılır; "The New Pope" bozulmaz).
const _hobbyStop = <String>{
  'hobi',
  'hobim',
  'hobiler',
  'hobilerim',
  'hobby',
  'hobbies',
  'ekle',
  'ekleyin',
  'olustur',
  'edindim',
  'add',
  'is',
  'olarak',
  'yeni',
  'new',
  'a',
  'my',
  'an',
};

/// TR tür adı hâlleri: her zaman atılır ("Inception filmini izledim").
const _nounTr = <String>{
  'film',
  'filmi',
  'filmini',
  'filmleri',
  'dizi',
  'diziyi',
  'dizisini',
  'kitap',
  'kitabi',
  'kitabini',
  'oyun',
  'oyunu',
  'oyununu',
  'belgesel',
  'belgeseli',
  'anime',
};

/// EN tür adı: yalnız "the movie Inception" kalıbında (önünde tanımlık, ardında
/// ad) atılır; "Squid Game", "Game of Thrones" bozulmaz.
const _nounEn = <String>{
  'movie',
  'movies',
  'film',
  'show',
  'series',
  'book',
  'game',
  'documentary',
  'anime',
};
const _article = <String>{'the', 'a', 'an', 'this', 'that', 'some'};

/// Yalnız TR hâl eki: "Dune'u" → "Dune"; "Schindler's" korunur.
const _trSuffix = <String>{
  'u',
  'i',
  'yu',
  'yi',
  'nu',
  'ni',
  'a',
  'e',
  'ya',
  'ye',
  'da',
  'de',
  'dan',
  'den',
  'nin',
  'nun',
  'in',
  'un',
  'la',
  'le',
  'yla',
  'yle',
};

final _edge = RegExp(r'^[\s"“”‘’()\[\]:\-–,.!]+|[\s"“”‘’()\[\]:\-–,.!]+$');
final _clauseSplit = RegExp(r'[;!\n]+|(?<!\d)\.(?=\s|$)|,\s');

/// Parçanın adı: durdurma sözcükleri atılır, kalan özgün yazımıyla birleşir.
/// null = ad yok / okunamadı.
String? _title(String clause, {required bool hobby}) {
  final toks = <(String, String)>[]; // (özgün, katlanmış)
  for (final raw in clause.split(RegExp(r'\s+'))) {
    var t = raw.replaceAll(_edge, '');
    if (t.isEmpty) continue;
    var f = foldTr(t);
    if (_stop.contains(f) || (hobby && _hobbyStop.contains(f))) continue;
    final k = f.indexOf("'");
    if (k > 0 && _trSuffix.contains(f.substring(k + 1))) {
      t = t.substring(0, k);
      f = f.substring(0, k);
      if (_stop.contains(f)) continue;
    }
    toks.add((t, f));
  }
  final keep = List<bool>.filled(toks.length, true);
  for (var i = 0; i < toks.length; i++) {
    final f = toks[i].$2;
    if (_nounTr.contains(f)) keep[i] = false;
    if (_nounEn.contains(f) &&
        i > 0 &&
        _article.contains(toks[i - 1].$2) &&
        i < toks.length - 1) {
      keep[i] = false;
      keep[i - 1] = false;
    }
  }
  final out = [
    for (var i = 0; i < toks.length; i++)
      if (keep[i]) toks[i],
  ];
  // Yalnız genel sözcük kaldıysa ("a movie", "the game") ad yoktur.
  if (out.isEmpty ||
      out.every(
        (e) =>
            _article.contains(e.$2) || _nounEn.contains(e.$2) || e.$2 == 'one',
      )) {
    return null;
  }
  final title = out.map((e) => e.$1).join(' ');
  if (out.length > 7 || title.length > 80) return null;
  // Birden çok ad ("Inception ve Dune"): tek tek yazılmalı.
  if (out.any((e) => const {'ve', 'and', '&', 'ile'}.contains(e.$2))) {
    return null;
  }
  return title;
}

bool _hasVerb(String f) =>
    _hobby.hasMatch(f) || _verbs.any((v) => v.re.hasMatch(f));

LocalLifestyleParse parseLocalLifestyle(String text) {
  final f = foldTr(text);
  if (f.trim().isEmpty || !_hasVerb(f)) return const LocalLifestyleParse();
  if (_block.hasMatch(f) || lifeTextNegated(f) || lifeTextOther(f)) {
    return const LocalLifestyleParse();
  }
  // Tek parça kuralı: ikinci bir parça (virgül/nokta) varsa hiçbiri yazılmaz.
  final clauses = [
    for (final c in text.split(_clauseSplit))
      if (c.trim().isNotEmpty) c.trim(),
  ];
  if (clauses.length > 1) return LocalLifestyleParse(mixed: clauses);
  final clause = clauses.isEmpty ? text.trim() : clauses.single;
  final cf = foldTr(clause);
  // Yazışma/sağlık sözü ("tahlil sonuçlarını okudum") yaşam tarzı değildir.
  if (_notTitle.hasMatch(cf)) return const LocalLifestyleParse();

  ActivityCategory category;
  ActivityStatus status;
  if (_hobby.hasMatch(cf)) {
    category = ActivityCategory.hobby;
    status = ActivityStatus.inProgress;
  } else {
    final hits = [
      for (final v in _verbs)
        if (v.re.hasMatch(cf)) v,
    ];
    if (hits.length != 1) {
      // Birden çok eylem ("izledim ve okudum"): belirsiz.
      return hits.isEmpty
          ? const LocalLifestyleParse()
          : LocalLifestyleParse(mixed: [clause]);
    }
    category = hits.single.category;
    status = hits.single.status;
  }
  final title = _title(clause, hobby: category == ActivityCategory.hobby);
  if (title == null) return const LocalLifestyleParse(askTitle: true);
  return LocalLifestyleParse(
    candidates: [
      LifestyleCandidate(
        category: category,
        title: title,
        status: status,
        raw: text.trim(),
        yesterday: RegExp(r'\bdun\b|\byesterday\b').hasMatch(cf),
      ),
    ],
  );
}
