/// LIFE-122a (E23 ilgili kayıt, adım 1, dilim a): yalnız ÖNERİ hesabı.
///
/// Kullanıcı yazarken ya da anlatırken taslak metinle anlamlı kelime paylaşan
/// mevcut kayıt, varlık ya da beyin anısını en çok [RelatedRecordParams.limit]
/// öneri olarak döndürür. Saf hesap: depo okuma/yazma, sohbet, bildirim, AI,
/// gömme (LIFE-103a) ve kayıtlar arası bağ kurma YOK. Bağlama ayrı, kullanıcının
/// onayladığı sonraki adımdır.
///
/// Eşleşme sözcükseldir: Türkçe katlamalı küçük harf, 3+ harfli parçalar,
/// yalnız sayı ve durak kelimeleri atılır; 4+ harfte ön ek eşleşmesi (Türkçe
/// ekler: "koşu" ~ "koşuya"). Aynı kategori yalnız eşitlik bozucudur.
enum RelatedRecordKind { entry, entity, memoryFact }

/// Teknik varsayılanlar; hepsi değiştirilebilir.
class RelatedRecordParams {
  const RelatedRecordParams({
    this.limit = kRelatedRecordDefaultLimit,
    this.minMatchedTerms = 1,
    this.minPrefixLength = 4,
    this.commonTermMinCandidates = 10,
    this.commonTermMaxFraction = 0.2,
    this.includeSensitive = false,
    this.includeArchived = false,
  });

  /// En çok öneri sayısı.
  final int limit;

  /// Öneri için gereken en az farklı eşleşen taslak kelimesi.
  final int minMatchedTerms;

  /// Ön ek eşleşmesinde kısa kelimenin en az uzunluğu.
  final int minPrefixLength;

  /// Ortak kelime süzgeci en az bu kadar uygun adayda devreye girer.
  final int commonTermMinCandidates;

  /// Uygun adayların bu oranından FAZLASINA uyan taslak kelimesi yok sayılır.
  final double commonTermMaxFraction;

  /// Hassas kategori kayıtları önerilsin mi (rıza bağlama dilimindedir).
  final bool includeSensitive;

  /// Arşivli kayıtlar önerilsin mi.
  final bool includeArchived;
}

const int kRelatedRecordDefaultLimit = 3;

/// Kullanıcının yazmakta olduğu taslak.
class RelatedRecordDraft {
  const RelatedRecordDraft({
    required this.text,
    this.categoryId,
    this.editingId,
  });

  final String text;

  /// Taslağın kategorisi (biliniyorsa); yalnız eşitlik bozucu.
  final String? categoryId;

  /// Düzenlenen kaydın id'si; kendisi önerilmez.
  final String? editingId;
}

/// Öneri adayı; çağıran (sonraki bağlama dilimi) tek depodan doldurur.
class RelatedRecordCandidate {
  const RelatedRecordCandidate({
    required this.id,
    required this.kind,
    required this.text,
    required this.occurredAt,
    this.categoryId,
    this.isSensitive = false,
    this.isArchived = false,
    this.isDeleted = false,
  });

  final String id;
  final RelatedRecordKind kind;

  /// Eşleşmeye giren metin (kategori adı + not + değer, varlık adı, olgu).
  final String text;
  final String? categoryId;

  /// An (UTC ya da yerel; karşılaştırma an üzerinden).
  final DateTime occurredAt;
  final bool isSensitive;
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

  /// Eşleşen farklı taslak kelimesi sayısı.
  final int score;

  /// Eşleşen taslak kelimeleri (katlanmış, sıralı).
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
  'veya', 'yada', 'icinde', 'diye', 'gun', 'sey',
  // EN
  'the', 'and', 'with', 'for', 'today', 'was', 'were', 'have', 'had', 'has',
  'this', 'that', 'from', 'but', 'are', 'you', 'yesterday', 'just',
  'some', 'very', 'about', 'then', 'into', 'did',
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

final RegExp _splitter = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final RegExp _apostropheSuffix = RegExp("['’]\\p{L}+", unicode: true);
final RegExp _digitsOnly = RegExp(r'^\p{N}+$', unicode: true);

/// Metni katlanmış, sırası korunmuş, tekrarsız anlamlı parçalara böler.
List<String> normalizeRelatedTokens(String text) {
  final lower = text
      // Kesme işaretinden sonraki ek atılır ("Ayşe'yle" → "Ayşe").
      .replaceAll(_apostropheSuffix, '')
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('̇', '');
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(_fold[ch] ?? ch);
  }
  final out = <String>[];
  final seen = <String>{};
  for (final part in buf.toString().split(_splitter)) {
    if (part.length < 3) continue;
    if (_digitsOnly.hasMatch(part)) continue;
    if (_stopWords.contains(part)) continue;
    if (seen.add(part)) out.add(part);
  }
  return out;
}

bool _termsMatch(String a, String b, int minPrefix) {
  if (a == b) return true;
  final short = a.length <= b.length ? a : b;
  final long = identical(short, a) ? b : a;
  return short.length >= minPrefix && long.startsWith(short);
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
  final draftTerms = normalizeRelatedTokens(draft.text);
  if (draftTerms.isEmpty || params.limit <= 0) return const [];

  final eligible = <RelatedRecordCandidate>[];
  for (final cand in candidates) {
    if (cand.isDeleted) continue;
    if (draft.editingId != null && cand.id == draft.editingId) continue;
    if (cand.occurredAt.isAfter(now)) continue;
    if (cand.isSensitive && !params.includeSensitive) continue;
    if (cand.isArchived && !params.includeArchived) continue;
    eligible.add(cand);
  }
  if (eligible.isEmpty) return const [];

  // Aday başına hangi taslak kelimeleri eşleşiyor.
  final matches = <List<String>>[];
  final docFreq = <String, int>{};
  for (final cand in eligible) {
    final candTerms = normalizeRelatedTokens(cand.text);
    final hit = <String>[
      for (final d in draftTerms)
        if (candTerms.any((t) => _termsMatch(d, t, params.minPrefixLength))) d,
    ];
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
    return a.$1.id.compareTo(b.$1.id);
  });

  return List.unmodifiable([for (final e in scored.take(params.limit)) e.$1]);
}
