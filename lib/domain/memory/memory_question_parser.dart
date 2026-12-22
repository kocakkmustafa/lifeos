import 'package:lifeos/domain/memory/memory_query.dart';

/// LIFE-P0-05 — Türkçe/İngilizce soru → [MemoryQuery]. Deterministik, kural
/// tabanlı; LLM/ağ yok. Anlaşılmayan soru `null` döner; soru metni hiçbir yere
/// kaydedilmez.
///
/// Normalleştirme: I/İ/ı → i, Türkçe harfler ASCII'ye (ş→s, ç→c, ğ→g, ö→o,
/// ü→u), küçük harf, noktalama/çok boşluk → tek boşluk. Eşleştirme önek
/// tabanlıdır ("faturalarımı", "bills").
class MemoryQuestionParser {
  const MemoryQuestionParser._();

  /// Aşırı uzun metin anlaşılmaz sayılır.
  static const int maxQuestionLength = 200;

  /// [now] bugünkü gün bilgisi için ayrılmıştır; dönemler motorda çözülür.
  ///
  /// Kural: tanınmayan/belirsiz dönem, olumsuz ve ödeme-durumu soruları,
  /// bitmiş garanti soruları ve bozuk N → `null` (sessizce `all`/`upcoming`e
  /// düşülmez; yanlış aralıkla cevap verilmez).
  static MemoryQuery? parse(String question, DateTime now) {
    if (question.length > maxQuestionLength) return null;
    if (_minusDigit.hasMatch(question)) return null;
    final norm = normalize(question);
    // YENI-70d: normalleştirme ASCII dışını attığı için ja/ko/zh/hi/ar (ve
    // es/it/id/pl) garanti sözcüğü ham metinde aranır; yalnız o varsa boş
    // normalleştirilmiş metin kabul edilir.
    final lower = question.toLowerCase();
    final warrantyIntl = _warrantyIntl.hasMatch(lower);
    if (norm.isEmpty && !warrantyIntl) return null;
    final s = ' $norm ';
    final tokens = norm.split(' ');

    // Olumsuz / ödeme-durumu / bitmiş garanti: bu sürümde yanıtlanamaz.
    if (_negation.hasMatch(s) ||
        tokens.any(_negTokens.hasMatch) ||
        tokens.any(_expired.hasMatch)) {
      return null;
    }

    // YENI-70d: garantisi olmayan / bitmiş soruları bütün dillerde yanıtsız.
    if ((warrantyIntl || tokens.any(_warranty.hasMatch)) &&
        (_noWarranty.hasMatch(s) || _noWarrantyIntl.hasMatch(lower))) {
      return null;
    }

    final topic = _topic(s, tokens, warrantyIntl);
    if (topic == null) return null;

    // Diğer 12 dil: normalleştirme ASCII dışını attığı için "yakında" sözcükleri
    // ham (yalnız küçük harfe çevrilmiş) metinde Unicode sınırlarıyla aranır.
    final period = _period(s, _soonIntl.hasMatch(lower));
    if (period == null) return null;

    final intent = _count.hasMatch(s)
        ? MemoryIntent.count
        : _exists.hasMatch(s)
        ? MemoryIntent.exists
        : MemoryIntent.list;

    return MemoryQuery(topic: topic, period: period, intent: intent);
  }

  /// Büyük/küçük harf ve Türkçe harf güvenli normalleştirme.
  static String normalize(String input) {
    final b = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final mapped = switch (ch) {
        'İ' || 'I' || 'ı' || 'î' || 'Î' => 'i',
        'Ş' || 'ş' => 's',
        'Ç' || 'ç' => 'c',
        'Ğ' || 'ğ' => 'g',
        'Ö' || 'ö' => 'o',
        'Ü' || 'ü' || 'û' || 'Û' => 'u',
        'â' || 'Â' => 'a',
        _ => ch.toLowerCase(),
      };
      b.write(mapped);
    }
    return b
        .toString()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r' +'), ' ')
        .trim();
  }

  static MemoryTopic? _topic(
    String s,
    List<String> tokens, [
    bool warrantyIntl = false,
  ]) {
    // Tutar/toplam soruları (harcama, gelir, "ne kadar") desteklenmez; motor
    // dürüstçe "unsupported" der. Tutar toplamı türetmek yasak.
    if (_financePhrase.hasMatch(s) || tokens.any(_finance.hasMatch)) {
      return MemoryTopic.finance;
    }
    final hits = <MemoryTopic>{
      if (tokens.any(_bill.hasMatch)) MemoryTopic.bill,
      if (tokens.any(_appointment.hasMatch)) MemoryTopic.appointment,
      if (warrantyIntl || tokens.any(_warranty.hasMatch)) MemoryTopic.warranty,
    };
    if (hits.length > 1) return null; // belirsiz: tek konu sor
    if (hits.length == 1) return hits.first;
    if (_healthPhrase.hasMatch(s) || tokens.any(_health.hasMatch)) {
      return MemoryTopic.health;
    }
    return null;
  }

  /// Dönem; tanınmayan/belirsiz ifadede `null` (çağıran soruyu reddeder).
  static MemoryPeriod? _period(String s, [bool soonIntl = false]) {
    MemoryPeriod? explicit;
    var hits = 0;
    var weakUpcoming = soonIntl;

    for (final m in _modPhrase.allMatches(s)) {
      final mod = m.group(1)!;
      final num = m.group(2);
      final unit = _unitClass(m.group(3)!);
      final isNext = _nextMods.contains(mod);
      final isPast = mod == 'son' || mod == 'last' || mod == 'past';
      if (unit == _Unit.other) {
        if (num != null) return null; // "son 3 fatura"
        if (isNext) {
          weakUpcoming = true; // "gelecek randevular", "next bill"
        } else if (isPast ||
            mod == 'gecen' ||
            mod == 'onceki' ||
            mod == 'previous') {
          return null; // "son faturam", "past due": belirsiz
        }
        continue;
      }
      MemoryPeriod? p;
      if (num != null) {
        if (num.contains(' ') || num.length > 3) return null; // 5.5, 1,000
        final n = int.parse(num);
        if (n < 1 || n > MemoryPeriod.maxDays || unit != _Unit.day) return null;
        if (isNext) {
          p = MemoryPeriod(MemoryPeriodKind.nextDays, n);
        } else if (isPast) {
          p = MemoryPeriod(MemoryPeriodKind.lastDays, n);
        } else {
          return null;
        }
      } else if (mod == 'gecen' || mod == 'last') {
        p = switch (unit) {
          _Unit.month => const MemoryPeriod(MemoryPeriodKind.lastMonth),
          _Unit.week => const MemoryPeriod(MemoryPeriodKind.lastWeek),
          _ => null,
        };
      } else if (mod == 'bu' || mod == 'this') {
        p = switch (unit) {
          _Unit.month => const MemoryPeriod(MemoryPeriodKind.thisMonth),
          _Unit.week => const MemoryPeriod(MemoryPeriodKind.thisWeek),
          _ => null,
        };
      }
      if (p == null) return null; // önümüzdeki ay, son 2 hafta, geçen sene ...
      explicit = p;
      hits++;
    }

    // Kalan (eşleşmemiş) ifadeler.
    final rest = s.replaceAll(_modPhrase, ' ');
    if (_looseDuration.hasMatch(rest)) return null; // "7 gün içinde"
    for (final t in rest.trim().split(' ')) {
      if (_unsupportedTime.hasMatch(t)) return null;
      if (_tomorrow.hasMatch(t)) {
        explicit = const MemoryPeriod(MemoryPeriodKind.tomorrow);
        hits++;
      } else if (_today.hasMatch(t)) {
        explicit = const MemoryPeriod(MemoryPeriodKind.today);
        hits++;
      } else if (_weakUpcoming.hasMatch(t)) {
        weakUpcoming = true;
      }
    }
    if (hits > 1) return null;
    if (explicit != null) return explicit;
    return weakUpcoming
        ? const MemoryPeriod(MemoryPeriodKind.upcoming)
        : MemoryPeriod.all;
  }

  static _Unit _unitClass(String u) {
    if (RegExp(r'^(?:gun\w*|days?)$').hasMatch(u)) return _Unit.day;
    if (RegExp(r'^(?:ay|ayki|ayin|aya|months?)$').hasMatch(u)) {
      return _Unit.month;
    }
    if (RegExp(r'^(?:hafta\w*|weeks?)$').hasMatch(u)) return _Unit.week;
    if (RegExp(r'^(?:yil\w*|sene\w*|years?)$').hasMatch(u)) return _Unit.year;
    return _Unit.other;
  }

  static const _nextMods = {'onumuzdeki', 'sonraki', 'gelecek', 'next'};

  // Konu: TOKEN SINIRI (billion/billing, giderim/gelirken eşleşmez); Türkçe
  // ekler (faturalarım, randevum, garantisi) \w* ile korunur.
  static final _bill = RegExp(r'^(?:fatura\w*|bills?|invoices?)$');
  static final _appointment = RegExp(
    r'^(?:randevu\w*|appointments?|meetings?|toplanti\w*)$',
  );
  static final _warranty = RegExp(r'^(?:garanti\w*|warrant(?:y|ies))$');
  static final _finance = RegExp(
    r'^(?:harca\w*|gider(?:ler(?:im(?:i)?)?|i|leri)?|expens\w*|spen[dt]\w*|gelir(?:ler(?:im(?:i)?)?|im(?:i)?)?|income\w*|maas\w*|salar(?:y|ies)|toplam\w*|total\w*)$',
  );
  static final _financePhrase = RegExp(r' (?:how much|ne kadar) ');
  static final _health = RegExp(
    r'^(?:water|uyku\w*|sleep\w*|adim\w*|steps?|kafein\w*|caffeine|kahve\w*|coffee|antrenman\w*|workout\w*|mood)$',
  );
  static final _healthPhrase = RegExp(r' ruh hali ');

  // Olumsuz / ödeme-durumu soruları (ödeme durumu tutulmaz).
  static final _negation = RegExp(
    r' (?:yok mu|yokmu|don t|do not|doesn t|does not|haven t|have not|never|not|no|hic|degil) ',
  );
  static final _negTokens = RegExp(
    r'^(?:odemedigim\w*|odemedim\w*|odenmemis\w*|odenmeyen\w*|odemedik|odemem|odenecek\w*|unpaid|overdue|gecikmis\w*|gecikti\w*|vadesi\w*)$',
  );
  // Bitmiş garanti bu sürümde sorgulanamaz.
  static final _expired = RegExp(
    r'^(?:biten|bitmis\w*|bitti|dolan|dolmus\w*|expired|ended)$',
  );

  static final _minusDigit = RegExp(r'[-\u2212]\s*\d');
  // (değiştirici) [N] (birim): N yalnız tam sayı grupları; "5.5" → "5 5".
  static final _modPhrase = RegExp(
    r' (onumuzdeki|sonraki|gelecek|next|son|gecen|onceki|previous|last|past|this|bu)(?: (\d+(?: \d+)*))? ([a-z]+)(?= )',
  );
  static final _looseDuration = RegExp(
    r' \d+ (?:gun|day|hafta|week|ay|month|yil|year)\w* ',
  );
  static final _unsupportedTime = RegExp(
    r'^(?:yil\w*|sene\w*|years?|ay|aylik|hafta\w*|weeks?|weekly|months?|monthly|haftaya|dun|yesterday|yarindan)$',
  );
  static final _tomorrow = RegExp(r'^(?:yarin|tomorrow)$');
  static final _today = RegExp(r'^(?:bugun|today)$');
  static final _weakUpcoming = RegExp(
    r'^(?:yaklasan\w*|upcoming|soon|yakinda|bitecek\w*|dolacak\w*|yaklasiyor|gelecek|gelecekte\w*|onumuzdeki|sonraki|next)$',
  );

  // YENI-70c: "yakında / yaklaşan" sözcükleri, tr/en dışındaki 12 dil. Latin,
  // Hangul, Devanagari ve Arapçada sözcük sınırı Unicode harf/işaret/rakam
  // bakışıyla kurulur ("baldrian", "जल्दबाजी", "قريبتي" eşleşmez). Han yazısında
  // boşluk yoktur: ja'da Han sözcüğü yanındaki Han harfiyle birleşirse sayılmaz
  // ("最近日本"); zh'de yalnız birleşik, tek başına anlamı kayan sözcükler
  // (即将, 快要, 临近) alınır, "马上" gibi alt dize tuzağı olanlar alınmaz.
  static const _lb = r'(?<![\p{L}\p{M}\p{N}])';
  static const _rb = r'(?![\p{L}\p{M}\p{N}])';
  static const _hanLb = r'(?<!\p{Script=Han})';
  static const _hanRb = r'(?!\p{Script=Han})';
  static final _soonIntl = RegExp(
    '$_lb(?:'
    // de
    r'bald|demn[äa]chst|bevorstehend\p{L}*|anstehend\p{L}*'
    // fr
    r'|bient[ôo]t|prochainement|[àa] venir'
    // es
    r'|pronto|pr[óo]ximamente|por vencer'
    // pt
    r'|em breve|brevemente|a vencer|perto de vencer'
    // it
    r'|presto|a breve|prossimamente|in scadenza'
    // id
    r'|segera|akan (?:datang|berakhir|habis|kedaluwarsa)|sebentar lagi'
    // pl
    r'|wkr[óo]tce|nied[łl]ugo|nadchodz[ąa]c\p{L}*|zbli[żz]aj[ąa]c\p{L}*'
    // ko
    r'|곧|임박\p{L}*|머지않아|다가오는'
    // hi
    r'|जल्द|जल्दी ही|शीघ्र|आने वाले'
    // ar
    r'|قريبا\u064B?|وشيك\p{L}*|على وشك'
    ')$_rb'
    // ja (kana: Japonca bitişik yazılır, sınır yok)
    r'|もうすぐ|まもなく'
    // ja (Han: yanında Han harfi varsa sayılmaz)
    '|$_hanLb(?:近日中?|間近)$_hanRb'
    // zh
    r'|即将|即將|快要|临近|臨近',
    unicode: true,
  );

  // YENI-70d: "garanti" konu sözcüğü, tr/en/de/fr/pt dışındaki diller (de/fr/pt
  // "garanti\w*" ile zaten tanınır). Aynı Unicode sınır kuralları: Latin,
  // Hangul, Devanagari, Arapçada sol sınır harf/işaret/rakam bakışıyla
  // ("xgarantía", "अवारंटी", "مضمان" eşleşmez; sağ tarafta ek serbest).
  // Han: ja'da sözcük başka Han harfine bitişikse sayılmaz ("連帯保証",
  // "保証人"); zh'de sözcükler birleşik olduğundan alt dize tuzağı yoktur.
  static final _warrantyIntl = RegExp(
    '$_lb(?:'
    // es, it, id, pl (es: garantía; it: garanzia; id: garansi; pl: gwarancja)
    r'garant[íi]a|garanz\p{L}*|garansi|gwarancj\p{L}*'
    // ko (보증금/보증인 = depozito/kefil: sayılmaz)
    r'|(?:품질)?보증(?!금|인)|워런티|워렌티'
    // hi
    r'|वारंटी|गारंटी'
    // ar
    r'|(?:وال|بال|لل|ال)?ضمان(?:ات)?'
    ')'
    // ja (Han: yanında Han harfi varsa sayılmaz)
    '|$_hanLb保証(?:期間|書|一覧)?$_hanRb'
    // zh
    r'|保修|保固|质保|質保',
    unicode: true,
  );

  // YENI-70d: garantisi olmayan ya da bitmiş (yalnız garanti sorusunda
  // uygulanır). tr/en, normalleştirilmiş metin; genel kurallar yukarıda.
  static final _noWarranty = RegExp(
    r' (?:garantisiz\w*|yok|olmayan\w*|kalmayan\w*|kalmadi|doldu|gecmis\w*'
    r'|sona er(?:en|mis|di)\w*'
    r'|without|lapsed|void|out of|no longer|(?:isn|aren|wasn|weren|hasn|won|can) t) ',
  );

  // Diğer diller, ham metin. "Yakında biter" biçimleri (vence, scadenza,
  // expire, wygasa, berakhir, 끝나는, 切れる, 即将到期, जल्द खत्म, ينتهي) bilerek
  // dışarıda. Boşluklu yazılarda iki yanda sınır aranır: "nie" ≠ "niedługo"
  // (yakında), "لا" ≠ "لابتوب". ko/ja/zh bitişik yazılır, sınır yok.
  static final _noWarrantyIntl = RegExp(
    '$_lb(?:'
    // de
    r'ohne|kein\p{L}*|nicht|abgelaufen\p{L}*|ausgelaufen\p{L}*|erloschen\p{L}*'
    // fr ("expire/termine" şimdiki zaman: sayılmaz)
    r"|sans|pas|aucun\p{L}*|hors|expirée?s?|expirees?|terminée?s?|échue?s?"
    // pt
    r'|sem|n[ãa]o|nenhum\p{L}*|fora d[ae]|venceu|venceram|expirou|acabou|terminou'
    // es
    r'|sin|ning[úu]n\p{L}*|fuera de|vencid\p{L}*|venci[óo]|vencieron'
    r'|caducad\p{L}*|caduc[óo]|expirad\p{L}*|expir[óo]|terminad\p{L}*|termin[óo]'
    // it
    r'|senza|non|privo|nessun\p{L}*|fuori|scadut\p{L}*|terminat\p{L}*'
    r'|esaurit\p{L}*|finit[aeio]'
    // id
    r'|tanpa|tidak|belum|bukan|di luar|(?:sudah|telah|udah) (?:berakhir|lewat)'
    r'|(?<!akan )(?<!segera )(?:habis|k[ea]dalu(?:w)?arsa)'
    // pl
    r'|nie|bez|brak\p{L}*|niewa[żz]n\p{L}*|wygas[łl]\p{L}*|min[ęe][łl]\p{L}*'
    r'|przeterminowan\p{L}*|sko[ńn]cz(?:on|y[łl])\p{L}*|up[łl]yn[ęe][łl]\p{L}*'
    r'|po gwarancji'
    // hi
    r'|नहीं|नही|बिना|बगैर|बाहर|चुक[ीा]|चुके|एक्सपायर्ड'
    r'|(?:खत्म|ख़त्म|समाप्त) (?:हो (?:गई|गया|गयी|गए)|हुई|हुआ|हुए)'
    // ar
    r'|لا|لم|لن|بدون|بلا|ليس\p{L}*|غير|دون|خارج'
    r'|(?:وال|بال|لل|ال)?منته(?:ي\p{L}*|\u064D)|[اإ]نتهى|[اإ]نتهت'
    r'|[اإ]نقض[ىيت]\p{L}*'
    ')$_rb'
    // ko
    r'|없|(?<!머지)않|아닌|만료(?:된|됐|되었)|끝난|끝났|지난|종료(?:된|됐|되었)'
    // ja ("切れます" gelecek: sayılmaz)
    r'|ない|無い|なし|無し|ません|切れた|切れて|切れました|期限切れ|失効'
    r'|過ぎ[たて]|終わった|終わりました|終了し[たて]|対象外'
    // zh ("有没有" soru; "即将/快要 到期" yaklaşan: sayılmaz)
    r'|(?<!有)[没沒]|[无無未]保|不保|不在保|无需|失效|过保|過保|脱保|脫保|已超'
    r'|已结束|已結束|已(?:经|經)?到期|到期了|(?<![即将將快要会會])到期的'
    r'|(?<![即将將快要会會])[过過]期',
    unicode: true,
  );

  static final _count = RegExp(r' (?:kac|how many|number of) ');
  static final _exists = RegExp(
    r' (?:var mi|varmi|any|is there|are there|do i have|have i) ',
  );
}

enum _Unit { day, week, month, year, other }
