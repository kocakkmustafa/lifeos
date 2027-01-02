// LIFE-UI-10 — AI kapalıyken sohbetten YAŞAM TARZI kaydı (izlenen / okunan /
// oynanan / hobi), cihazda kural tabanlı. Saf Dart; ağ yok, AI yok, yazma yok.
//
// Kurallar: ad UYDURULMAZ (yoksa sorulur); soru, gelecek, olumsuz, alışkanlık
// ("her gün kitap okurum"), başkasına ait ve geçmiş-gün ("geçen hafta")
// cümleleri kart üretmez; tek mesajda birden çok parça varsa HİÇBİRİ yazılmaz.
import 'package:lifeos/core/domain/lifestyle_activity.dart'
    show ActivityCategory, ActivityStatus;
import 'package:lifeos/domain/text/circumflex_mark.dart';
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

/// Soru, istek/gelecek, koşul, olumsuz/yok, alışkanlık/genel/çoğul, eşlik
/// ("Ali ile"), geçmiş gün. Emin değilsek kart yok.
final _block = RegExp(
  r"\?|\b(?:yarin|gelecek|izleyecegim|okuyacagim|oynayacagim|yapacagim|will|"
  r"going to|gonna|tomorrow|tonight|if|eger|keske|wish|belki|maybe|yok|hic|never|"
  r"gecen|onceki|ago|ile|with|"
  // istek / niyet / olumsuz
  r"istiyor\w*|istedim|isterim|ihtiyac\w*|gerek\w*|edinmek|edinmeyi|"
  r"want\w*|would like|hope|need|degil\w*|"
  // soru
  r"m[iu]|ne|hangi|nasil|neden|nicin|kim|have i|did i|do i|should i|can i|"
  r"what|which|how|why|who|where|when|"
  // alışkanlık / genel / çoğul
  r"her\s+(?:gun|hafta|ay|aksam|sabah|gece)|gunde|haftada|ayda|yilda|hep|genelde|"
  r"sik sik|bazen|her zaman|aksamlari|sabahlari|geceleri|gunleri|"
  r"hafta sonlari|every|daily|weekly|always|usually|"
  r"often|sometimes|each|per day|a day|a week|a month|"
  r"books|movies|films|games|shows|novels|comics|cartoons?|"
  r"kitaplar\w*|filmler\w*|diziler\w*|oyunlar\w*|romanlar\w*|"
  r"cizgi\s+(?:film|dizi|roman)\w*|animasyon\w*)\b|"
  r"\blast (?:week|month|year|weekend)\b",
);

/// Tanınmayan zaman ifadesi: tarih UYDURULMAZ, kart yok.
final _timeUnknown = RegExp(
  r'\b(?:iki|uc|dort|bes|alti|yedi|sekiz|dokuz|on|\d+)\s+'
  r'(?:gun|hafta|ay|yil|saat|dakika)\w*|\bkac\s+(?:gun|hafta|ay|yil)|'
  r'\b(?:gun|hafta|ay|yil|saat)\s+once\b|'
  r'\b(?:two|three|four|five|six|seven|a few|\d+)\s+'
  r'(?:days?|weeks?|months?|years?|hours?)\b|'
  r'\b(?:pazartesi|sali|carsamba|persembe|cuma|cumartesi|pazar)\w*|'
  r'\b(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday)s?\b|'
  r'\b(?:ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|'
  r'aralik|january|february|march|april|june|july|august|september|october|'
  r'november|december)\b|\bweekends?\b|\bhafta\s*sonu\w*|\bbu gece\b',
);

/// Tanınan zaman ifadeleri (addan çıkarılır): yalnız dün/bugün düzeyi.
final _timeKnown = RegExp(
  r'\bdun\s+(?:gece|aksam|sabah)\b|\bdun\b|\bbugun\b|'
  r'\bbu\s+(?:hafta|aksam|sabah)\b|\baz\s+once\b|\bogleden\s+sonra\b|'
  r'\bsimdi\b|\byesterday\b|\btoday\b|\bthis\s+(?:week|morning|evening)\b|'
  r'\blast\s+night\b|\bright\s+now\b',
);

/// Okunan/izlenen/oynanan olmayan şeyler: kart çıkmaz (sağlık/yazışma sözü).
/// Kelime başı sınırlı: "izliyorum/okuyorum" ("yorum" ≠ yorum) etkilenmez.
final _notTitle = RegExp(
  r'\b(?:tahlil|sonuc|mesaj|mail|posta|rapor|haber|sozlesme|yorum|test|'
  r'results?|messages?|emails?|reports?|news|contract|labs?)\w*',
);

/// Ada sızan bağlaç/yer/platform: addan emin olunamaz → ad sorulur.
const _junk = <String>{
  'ama',
  'fakat',
  'ancak',
  'cunku',
  'yani',
  'sonra',
  'ondan',
  'ayrica',
  'but',
  'because',
  'then',
  'and',
  'though',
  'at',
  'cinema',
  'theater',
  'theatre',
  'sinema',
  'sinemada',
  'evde',
  'home',
  'tv',
  'netflix',
  'youtube',
  'disney',
  'hbo',
  'hulu',
  'steam',
  'playstation',
  'xbox',
  'ps5',
  'ps4',
};

/// Değerlendirme sözcüğü: başlık mı yorum mu ayırt edilemez → ad sorulur.
const _judge = <String>{
  'cok',
  'guzel',
  'harika',
  'iyi',
  'kotu',
  'sikici',
  'super',
  'muhtesem',
  'ilginc',
  'very',
  'great',
  'good',
  'bad',
  'amazing',
  'nice',
  'awesome',
  'boring',
  'really',
  'quite',
  'fantastic',
  'wonderful',
  'interesting',
};

/// Her iki uçtan atılan dolgu ("ben de", "tekrar", "called").
const _fill = <String>{
  'ben',
  'nihayet',
  'sonunda',
  'yine',
  'tekrar',
  'again',
  'finally',
  'also',
  'already',
  'just',
  'still',
  'recently',
  'ilk',
  'kez',
  'defa',
  'kere',
  'sey',
  'adli',
  'isimli',
  'named',
  'called',
  'titled',
};
const _fillLeft = <String>{'i', "i'm", "i've", "we're", "we've", 'we', 'im'};
const _fillRight = <String>{'da', 'de', 'ki', 'ya'};

/// Hobi tetikleyicileri: yalnız hobi cümlesinde ve yalnız uçlardan atılır.
const _hobbyLeft = <String>{
  'hobi',
  'hobim',
  'hobiler',
  'hobilerim',
  'hobby',
  'hobbies',
  'ekle',
  'ekleyin',
  'olustur',
  'yeni',
  'new',
  'a',
  'my',
  'an',
  'is',
  'add',
};
const _hobbyRight = <String>{
  'ekle',
  'ekleyin',
  'olustur',
  'edindim',
  'olarak',
  'hobi',
  'hobim',
};

/// TR tür adı, mülkiyet+belirtme hâli ("Inception filmini"): SAĞ uçtan atılır.
/// Apostrofsuz belirtme hâli (filmi/oyunu) ve çıplak tür adı ("Dark dizi")
/// başlıkla karışır → ad sorulur.
const _nounTrOwn = <String>{
  'filmini',
  'dizisini',
  'kitabini',
  'oyununu',
  'belgeselini',
  'animesini',
};
const _nounTrAmbig = <String>{
  'film',
  'filmi',
  'dizi',
  'diziyi',
  'kitap',
  'kitabi',
  'oyun',
  'oyunu',
  'belgesel',
  'belgeseli',
  'anime',
  'animeyi',
};

/// EN tür adı: yalnız BAŞTA "the movie Inception" kalıbında atılır; "Squid Game",
/// "Game of Thrones" bozulmaz.
const _nounEn = <String>{
  'movie',
  'film',
  'show',
  'series',
  'book',
  'game',
  'documentary',
  'anime',
};
const _article = <String>{'the', 'a', 'an', 'this', 'that', 'some'};

/// Yalnız TR BELİRTME eki: "Dune'u" → "Dune". Yönelme/bulunma ("Anadolu'da")
/// ve "Schindler's" korunur (başlığın parçası olabilir).
const _trSuffix = <String>{'u', 'i', 'yu', 'yi', 'nu', 'ni'};

final _edge = RegExp(r'^[\s"“”‘’()\[\]:\-–,.!]+|[\s"“”‘’()\[\]:\-–,.!]+$');
final _clauseSplit = RegExp(r'[;!\n]+|(?<!\d)\.(?=\s|$)|,\s');
final _selfVerb = RegExp(r'(?:[dt][iu]m|[iu]?yorum)$');

class _Tok {
  const _Tok(this.t, this.f, this.proper);
  final String t;
  final String f;

  /// Apostrof+belirtme eki taşıyordu: özel ad, tür adı sayılmaz.
  final bool proper;
}

final _frenchIle = RegExp(r'(?<!\p{L})[Îî]le(?!\p{L})', unicode: true);

/// Parçanın adı. Durdurma/tür sözcükleri YALNIZ uçlardan atılır; ortadan
/// asla ("The Last of Us", "Once Upon a Time", "Bir Zamanlar Anadolu'da").
/// null = ad yok / emin değilim (ad sorulur).
String? _title(String clause, {required bool hobby}) {
  final toks = <_Tok>[];
  for (final raw in clause.split(RegExp(r'\s+'))) {
    var t = raw.replaceAll(_edge, '');
    if (t.isEmpty) continue;
    var f = foldTr(t);
    var proper = false;
    final k = f.indexOf("'");
    if (k > 0 && _trSuffix.contains(f.substring(k + 1))) {
      t = t.substring(0, k);
      f = f.substring(0, k);
      proper = true;
    }
    toks.add(_Tok(t, f, proper));
  }
  // Yargı/bağlaç/platform sözcüğü: addan emin olunamaz.
  if (toks.any((e) {
    final head = e.f.split("'").first; // "Netflix'te" → netflix
    return _judge.contains(head) || _junk.contains(head);
  })) {
    return null;
  }
  var changed = true;
  while (changed && toks.isNotEmpty) {
    changed = false;
    final l = toks.first.f;
    if (_fill.contains(l) ||
        _fillLeft.contains(l) ||
        (hobby && _hobbyLeft.contains(l))) {
      toks.removeAt(0);
      changed = true;
      continue;
    }
    if (toks.length >= 3 &&
        _article.contains(l) &&
        _nounEn.contains(toks[1].f)) {
      toks.removeRange(0, 2);
      changed = true;
      continue;
    }
    final r = toks.last;
    if (_fill.contains(r.f) ||
        _fillRight.contains(r.f) ||
        (hobby && _hobbyRight.contains(r.f)) ||
        (!r.proper && _nounTrOwn.contains(r.f))) {
      toks.removeLast();
      changed = true;
    }
  }
  if (toks.isEmpty) return null;
  // Yalnız genel sözcük kaldıysa ("a movie", "bir film", "the game") ad yok.
  if (toks.every(
    (e) =>
        _article.contains(e.f) ||
        _nounEn.contains(e.f) ||
        _nounTrAmbig.contains(e.f) ||
        _nounTrOwn.contains(e.f) ||
        e.f == 'bir' ||
        e.f == 'one',
  )) {
    return null;
  }
  // Sonda çıplak/belirtme-hâli tür adı: başlık mı tür mü belirsiz → sor.
  if (toks.length >= 2 &&
      !toks.last.proper &&
      _nounTrAmbig.contains(toks.last.f)) {
    return null;
  }
  // Fiil artığı ("sıkıldım", "izliyordum"): addan emin değiliz.
  if (toks.any(
    (e) =>
        e.f.length >= 6 &&
        RegExp(r'^\p{Ll}', unicode: true).hasMatch(e.t) &&
        _selfVerb.hasMatch(e.f),
  )) {
    return null;
  }
  // Birden çok ad ("Inception ve Dune"): tek tek yazılmalı.
  if (toks.any(
    (e) =>
        const {'ve', 'and', '&', 'ile'}.contains(e.f) &&
        !_frenchIle.hasMatch(e.t),
  )) {
    return null;
  }
  final title = toks.map((e) => e.t).join(' ');
  if (toks.length > 6 || title.length > 80) return null;
  return title;
}

bool _hasVerb(String f) =>
    _hobby.hasMatch(f) || _verbs.any((v) => v.re.hasMatch(f));

/// [ms] aralıklarını boşlukla örter (katlanmış metinle özgün metin aynı uzunlukta).
String _blank(String text, Iterable<RegExpMatch> ms) {
  final c = text.split('');
  for (final m in ms) {
    for (var i = m.start; i < m.end && i < c.length; i++) {
      c[i] = ' ';
    }
  }
  return c.join();
}

LocalLifestyleParse parseLocalLifestyle(String text) {
  final f = foldTr(text);
  if (f.trim().isEmpty || !_hasVerb(f)) return const LocalLifestyleParse();
  // "Île" in a title is an island, not the Turkish "ile" (with).
  final asked = foldTr(joinedCircumflex(text).replaceAll(_frenchIle, 'isle'));
  if (_block.hasMatch(asked) || lifeTextNegated(f) || lifeTextOther(f)) {
    return const LocalLifestyleParse();
  }
  // Tek parça kuralı: ikinci bir parça (virgül/nokta) varsa hiçbiri yazılmaz.
  final clauses = [
    for (final c in text.split(_clauseSplit))
      if (c.trim().isNotEmpty) c.trim(),
  ];
  if (clauses.length > 1) return LocalLifestyleParse(mixed: clauses);
  final clause = joinedCircumflex(
    clauses.isEmpty ? text.trim() : clauses.single,
  );
  final cf = foldTr(clause);
  // Eşleme için uzunluk korunmalı; korunmuyorsa tanıma (muhafazakâr).
  if (cf.length != clause.length) return const LocalLifestyleParse();
  // Yazışma/sağlık sözü ("tahlil sonuçlarını okudum") yaşam tarzı değildir.
  if (_notTitle.hasMatch(cf)) return const LocalLifestyleParse();
  // Tanınmayan zaman ifadesi ("iki gün önce", "Salı günü", "on Monday"):
  // tarih uydurulmaz.
  if (_timeUnknown.hasMatch(cf)) return const LocalLifestyleParse();

  ActivityCategory category;
  ActivityStatus status;
  var blanked = _blank(clause, _timeKnown.allMatches(cf));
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
          : LocalLifestyleParse(mixed: clauses);
    }
    category = hits.single.category;
    status = hits.single.status;
    blanked = _blank(blanked, hits.single.re.allMatches(cf));
  }
  final title = _title(blanked, hobby: category == ActivityCategory.hobby);
  if (title == null) return const LocalLifestyleParse(askTitle: true);
  return LocalLifestyleParse(
    candidates: [
      LifestyleCandidate(
        category: category,
        title: circumflexAsTyped(title, text),
        status: status,
        raw: text.trim(),
        yesterday: RegExp(r'\bdun\b|\byesterday\b').hasMatch(cf),
      ),
    ],
  );
}
