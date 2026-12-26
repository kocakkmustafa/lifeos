/// LIFE-122a (E23 ilgili kayıt, adım 1, dilim a): yalnız ÖNERİ hesabı.
///
/// Kullanıcı yazarken ya da anlatırken taslak metinle anlamlı kelime paylaşan
/// mevcut kayıt, varlık ya da beyin anısını en çok [RelatedRecordParams.limit]
/// öneri olarak döndürür. Saf hesap: depo okuma/yazma, sohbet, bildirim, AI,
/// gömme (LIFE-103a) ve kayıtlar arası bağ kurma YOK. Bağlama ayrı, kullanıcının
/// onayladığı sonraki adımdır.
///
/// Eşleşme sözcükseldir: Türkçe katlamalı küçük harf, birleşik işaretler
/// atılır, 3+ harfli ve rakamsız parçalar, durak kelimeleri atılır; 4+ harfte
/// sınırlı ön ek eşleşmesi (Türkçe ekler: "koşu" ~ "koşuya"). Aynı kategori
/// yalnız eşitlik bozucudur.
///
/// Maliyet: O(aday × taslak terimi × aday terimi); taslak en çok
/// [RelatedRecordParams.maxDraftTerms] terimle sınırlıdır. Her tuş vuruşunda
/// çağırma, aday metin önbelleği ve gecikme bağlama dilimindedir.
enum RelatedRecordKind { entry, entity, memoryFact }

/// Teknik varsayılanlar; hepsi değiştirilebilir.
class RelatedRecordParams {
  const RelatedRecordParams({
    this.limit = kRelatedRecordDefaultLimit,
    this.minMatchedTerms = 1,
    this.minPrefixLength = 4,
    this.maxPrefixExtra = 4,
    this.maxDraftTerms = 32,
    this.commonTermMinCandidates = 10,
    this.commonTermMaxFraction = 0.2,
    this.enabledSensitive = const {},
    this.includeArchived = false,
  });

  /// En çok öneri sayısı.
  final int limit;

  /// Öneri için gereken en az eşleşme (taslak ve aday terimi birebir eşlenir).
  final int minMatchedTerms;

  /// Ön ek eşleşmesinde kısa kelimenin en az uzunluğu.
  final int minPrefixLength;

  /// Ön ek eşleşmesinde uzun kelimenin kısadan en çok bu kadar fazla harfi.
  final int maxPrefixExtra;

  /// Taslaktan alınan en çok terim (ilk geçenler).
  final int maxDraftTerms;

  /// Ortak kelime süzgeci en az bu kadar uygun adayda devreye girer.
  final int commonTermMinCandidates;

  /// Uygun adayların bu oranından FAZLASINA uyan taslak kelimesi yok sayılır.
  final double commonTermMaxFraction;

  /// L2-097: the sensitive categories the person turned on (the memory
  /// category switch of L2-096, unanswered = off). A candidate is suggested
  /// only when every one of its categories is here; one whose category is
  /// not known is never suggested. Empty = no sensitive record at all.
  final Set<String> enabledSensitive;

  /// Arşivli kayıtlar önerilsin mi.
  final bool includeArchived;
}

const int kRelatedRecordDefaultLimit = 3;

/// Tür + id: türler arası id çakışmasına karşı kimlik.
class RelatedRecordRef {
  const RelatedRecordRef(this.kind, this.id);

  final RelatedRecordKind kind;
  final String id;
}

/// L2-097: what a candidate is, as far as sensitive data goes. There is no
/// default: the caller states it for every candidate.
class RelatedRecordSensitivity {
  /// Known, and not sensitive.
  const RelatedRecordSensitivity.none() : categories = const {}, known = true;

  /// Known; belongs to these sensitive categories (empty = not sensitive).
  const RelatedRecordSensitivity.of(this.categories) : known = true;

  /// Not known: counts as sensitive and is never suggested.
  const RelatedRecordSensitivity.unknown()
    : categories = const {},
      known = false;

  final Set<String> categories;
  final bool known;

  /// May it be suggested while [enabled] categories are on?
  bool allowedBy(Set<String> enabled) =>
      known && enabled.containsAll(categories);
}

/// Kullanıcının yazmakta olduğu taslak.
class RelatedRecordDraft {
  const RelatedRecordDraft({required this.text, this.categoryId, this.editing});

  final String text;

  /// Taslağın kategorisi (biliniyorsa); yalnız eşitlik bozucu.
  final String? categoryId;

  /// Düzenlenen kayıt; kendisi önerilmez.
  final RelatedRecordRef? editing;
}

/// Öneri adayı; çağıran (sonraki bağlama dilimi) tek depodan doldurur.
class RelatedRecordCandidate {
  const RelatedRecordCandidate({
    required this.id,
    required this.kind,
    required this.text,
    required this.occurredAt,
    required this.sensitivity,
    this.terms,
    this.categoryId,
    this.isArchived = false,
    this.isDeleted = false,
  });

  final String id;
  final RelatedRecordKind kind;

  /// Eşleşmeye giren metin (kategori adı + not + değer, varlık adı, olgu).
  final String text;

  /// [normalizeRelatedTokens] of [text] when the caller already has them;
  /// null = they are made at each look.
  final List<String>? terms;
  final String? categoryId;

  /// An (UTC ya da yerel; karşılaştırma an üzerinden).
  final DateTime occurredAt;

  /// Hassas veri mi; varsayılanı yok, çağıran her aday için açıkça verir.
  final RelatedRecordSensitivity sensitivity;
  final bool isArchived;
  final bool isDeleted;
}

/// Öneri nesnesi; metin ve gösterim sonraki dilimdedir.
class RelatedRecordSuggestion {
  const RelatedRecordSuggestion({
    required this.id,
    required this.kind,
    required this.score,
    required this.matchedTerms,
    required this.sameCategory,
    required this.daysAgo,
  });

  final String id;
  final RelatedRecordKind kind;

  /// Birebir eşlenen (taslak terimi, aday terimi) çifti sayısı.
  final int score;

  /// Eşleşen taslak kelimeleri (katlanmış, alfabetik).
  final List<String> matchedTerms;
  final bool sameCategory;

  /// Yerel takvim günü farkı (0 = bugün).
  final int daysAgo;

  @override
  String toString() =>
      'RelatedRecordSuggestion($id, $kind, $score, $matchedTerms, '
      'sameCategory: $sameCategory, daysAgo: $daysAgo)';
}

const Set<String> _stopWords = {
  // TR (katlanmış)
  'bir', 've', 'ile', 'icin', 'bugun', 'dun', 'cok', 'daha', 'gibi', 'ama',
  'sonra', 'once', 'ben', 'sen', 'biz', 'siz', 'bu', 'su', 'o', 'de', 'da',
  'ki', 'mi', 'ne', 'var', 'yok', 'olan', 'oldu', 'kadar', 'her', 'hem',
  'veya', 'yada', 'icinde', 'diye', 'gun', 'sey', 'ona', 'onu', 'hic', 'ise',
  'yani', 'bunu', 'bunun', 'sunu', 'onun',
  // EN
  'the', 'and', 'with', 'for', 'today', 'was', 'were', 'have', 'had', 'has',
  'this', 'that', 'from', 'but', 'are', 'you', 'yesterday', 'just', 'some',
  'very', 'about', 'then', 'into', 'did', 'can', 'all', 'out', 'got', 'get',
  'his', 'she', 'how', 'now', 'one',
  // URL parçaları
  'http', 'https', 'www', 'com',
};

const Map<String, String> _fold = {
  'ı': 'i',
  'ç': 'c',
  'ğ': 'g',
  'ö': 'o',
  'ş': 's',
  'ü': 'u',
  'â': 'a',
  'î': 'i',
  'û': 'u',
};

/// Birleşik işaretler (NFD aksanları, U+0307 noktası, harekeler).
final RegExp _marks = RegExp(r'\p{M}', unicode: true);

/// Harf ya da rakamdan SONRA gelen kesme + en çok 5 harf: Türkçe özel ad eki
/// ("Ayşe'yle" → "Ayşe"). Tırnak olarak kullanılan baştaki kesme ve uzun
/// devam ("O'Connor") korunur.
final RegExp _apostropheSuffix = RegExp(
  "(?<=[\\p{L}\\p{N}])['’]\\p{L}{1,5}(?!\\p{L})",
  unicode: true,
);
final RegExp _splitter = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final RegExp _hasDigit = RegExp(r'\p{N}', unicode: true);

/// Metni katlanmış, sırası korunmuş, tekrarsız anlamlı parçalara böler.
List<String> normalizeRelatedTokens(String text) {
  final lower = text
      .replaceAll(_apostropheSuffix, '')
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase();
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(_fold[ch] ?? ch);
  }
  // Katlamadan sonra: NFD "s + U+0327" de "s" olur.
  final folded = buf.toString().replaceAll(_marks, '');
  final out = <String>[];
  final seen = <String>{};
  for (final part in folded.split(_splitter)) {
    if (part.length < 3) continue;
    // Rakam içeren parça (tutar, tarih, "350tl", "10km") rastlantı eşleşir.
    if (_hasDigit.hasMatch(part)) continue;
    if (_stopWords.contains(part)) continue;
    if (seen.add(part)) out.add(part);
  }
  return out;
}

bool _termsMatch(String a, String b, RelatedRecordParams p) {
  if (a == b) return true;
  final aShort = a.length <= b.length;
  final short = aShort ? a : b;
  final long = aShort ? b : a;
  return short.length >= p.minPrefixLength &&
      long.length - short.length <= p.maxPrefixExtra &&
      long.startsWith(short);
}

/// Taslak terimlerinden, her aday terimini en çok bir kez kullanarak eşlenenler.
List<String> _matchTerms(
  List<String> draftTerms,
  List<String> candTerms,
  RelatedRecordParams p,
) {
  final used = List<bool>.filled(candTerms.length, false);
  final hit = <String>[];
  for (final d in draftTerms) {
    for (var j = 0; j < candTerms.length; j++) {
      if (!used[j] && _termsMatch(d, candTerms[j], p)) {
        used[j] = true;
        hit.add(d);
        break;
      }
    }
  }
  return hit;
}

DateTime _localDay(DateTime t) {
  final l = t.toLocal();
  return DateTime.utc(l.year, l.month, l.day);
}

/// Taslakla ilgili kayıtları önerir; hiçbir şey yazmaz.
List<RelatedRecordSuggestion> suggestRelatedRecords({
  required RelatedRecordDraft draft,
  required List<RelatedRecordCandidate> candidates,
  required DateTime now,
  RelatedRecordParams params = const RelatedRecordParams(),
}) {
  final draftTerms = normalizeRelatedTokens(
    draft.text,
  ).take(params.maxDraftTerms).toList();
  if (draftTerms.isEmpty || params.limit <= 0) return const [];

  final editing = draft.editing;
  final eligible = <RelatedRecordCandidate>[];
  for (final cand in candidates) {
    if (cand.isDeleted) continue;
    if (editing != null && cand.kind == editing.kind && cand.id == editing.id) {
      continue;
    }
    if (cand.occurredAt.isAfter(now)) continue;
    if (!cand.sensitivity.allowedBy(params.enabledSensitive)) continue;
    if (cand.isArchived && !params.includeArchived) continue;
    eligible.add(cand);
  }
  if (eligible.isEmpty) return const [];

  final matches = <List<String>>[];
  final docFreq = <String, int>{};
  for (final cand in eligible) {
    final hit = _matchTerms(
      draftTerms,
      cand.terms ?? normalizeRelatedTokens(cand.text),
      params,
    );
    matches.add(hit);
    for (final d in hit) {
      docFreq[d] = (docFreq[d] ?? 0) + 1;
    }
  }

  final ignored = <String>{};
  if (eligible.length >= params.commonTermMinCandidates) {
    final maxCount = eligible.length * params.commonTermMaxFraction;
    docFreq.forEach((term, n) {
      if (n > maxCount) ignored.add(term);
    });
  }

  final today = _localDay(now);
  final scored = <(RelatedRecordSuggestion, DateTime)>[];
  for (var i = 0; i < eligible.length; i++) {
    final cand = eligible[i];
    final terms = matches[i].where((t) => !ignored.contains(t)).toList()
      ..sort();
    if (terms.isEmpty || terms.length < params.minMatchedTerms) continue;
    scored.add((
      RelatedRecordSuggestion(
        id: cand.id,
        kind: cand.kind,
        score: terms.length,
        matchedTerms: List.unmodifiable(terms),
        sameCategory:
            draft.categoryId != null && cand.categoryId == draft.categoryId,
        daysAgo: today.difference(_localDay(cand.occurredAt)).inDays,
      ),
      cand.occurredAt,
    ));
  }

  scored.sort((a, b) {
    final s = b.$1.score.compareTo(a.$1.score);
    if (s != 0) return s;
    if (a.$1.sameCategory != b.$1.sameCategory) {
      return a.$1.sameCategory ? -1 : 1;
    }
    final t = b.$2.compareTo(a.$2);
    if (t != 0) return t;
    final k = a.$1.kind.index.compareTo(b.$1.kind.index);
    if (k != 0) return k;
    return a.$1.id.compareTo(b.$1.id);
  });

  return List.unmodifiable([for (final e in scored.take(params.limit)) e.$1]);
}
