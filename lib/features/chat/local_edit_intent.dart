// LIFE-UI-08e — AI kapalıyken sohbetten "düzelt / sil" niyeti, cihazda kural
// tabanlı. Saf Dart; ağ yok, AI yok, yazma yok. Yalnız niyeti çıkarır; hangi
// kaydın etkileneceği sohbetin oturum günlüğünden eşlenir ve her değişiklik
// onay kartından geçer.
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/chat/local_life_intent.dart'
    show lifeTextNegated, lifeTextOther;

enum EditOp { delete, fix }

enum EditKind {
  any,
  multi,
  water,
  sleep,
  expense,
  income,
  mood,
  lab,
  med,
  habit,
  goal,
  plan,
  gratitude,

  /// LIFE-UI-10: yaşam tarzı kaydı (film/dizi/kitap/oyun/hobi).
  lifestyle,
}

/// Sohbetten güvenle silinen/düzeltilen türler (depo bazlı, tek kaynak).
const kEditableKinds = <EditKind>{
  EditKind.med,
  EditKind.habit,
  EditKind.goal,
  EditKind.gratitude,
};

/// LIFE-UI-11: kayıt türleri (ölçüm/finans/tahlil); yalnız SİLİNİR, düzeltilmez.
const kRecordKinds = <EditKind>{
  EditKind.water,
  EditKind.sleep,
  EditKind.expense,
  EditKind.income,
  EditKind.mood,
  EditKind.lab,
};

/// Sohbetten silinebilen türler (çeyrek planı bilerek dışarıda: sohbet plan
/// yazmaz, yalnız plana hedef ekler; planı silmek kullanıcının başka
/// hedeflerini de götürür).
const kDeletableKinds = <EditKind>{
  ...kEditableKinds,
  ...kRecordKinds,
  EditKind.lifestyle,
};

class LocalEditIntent {
  const LocalEditIntent({
    required this.op,
    required this.kind,
    this.bulk = false,
    this.newNumber,
    this.newUnit = '',
    this.newDose,
    this.folded = '',
  });
  final EditOp op;
  final EditKind kind;

  /// "tüm kayıtları sil": hiçbir şey yapılmaz, kullanıcı yönlendirilir.
  final bool bulk;
  final double? newNumber;
  final String newUnit;

  /// İlaç düzeltmesi: "10 mg" (metindeki yazımla).
  final String? newDose;
  final String folded;
}

final _delVerb = RegExp(
  r'\b(?:sil|silsene|silin|kaldir|delete|remove|erase)\b|geri al\b',
);
final _delStrict = RegExp(r'\b(?:sil|silsene|silin|delete|erase)\b');
final _delVerbSoft = RegExp(r'\bbirak\b');
final _notDelete = RegExp(r'sil bastan|silip bastan|\bsilinmez|\bsilme\b');
final _recordWord = RegExp(
  r'\bkay[ıi]t\w*|\bkaydi\w*|\bgirdi\w*|\bentry\b|\brecords?\b',
);
final _bulkWord = RegExp(
  r'\b(?:tum\w*|butun\w*|hepsi\w*|hepsini|her sey\w*|all|everything)\b',
);
final _fixMark = RegExp(
  r'yanlis (?:yazdim|girdim|kaydettim|yaptim)|\bwrong\b|'
  r'\b(?:duzelt|degistir|guncelle|fix|change)\b|'
  r'\d(?:[.,]\d+)?\s*(?:[\p{L}%]+\s*)?\byap(?:\s*[,;]|\s*$)|\bolarak duzelt\b|\bmake it\b',
  unicode: true,
);
final _addWord = RegExp(
  // Ekleme KOMUTU ("eklediğim" bir komut değildir).
  r'\bekle(?:yin|sene)?\b|\bolustur\b|\bkaydet\b|\badd\b|\bcreate\b|\bset\b|'
  r'\bsukran\w*\s*:|\bgrateful for\b|\bgratitude\s*:',
);
// Fix'te "değil" ("3 değil 2 bardak") meşru; delete'te olumsuzdur.
final _hardBlock = RegExp(
  r"\?|\b(?:dun|yarin|gecen|yesterday|tomorrow)\b|\blast (?:week|month|year|night)|\b(?:sildim|silmek|"
  r"silmem|silmedim|duzeltmedim)\b|\b(?:don'?t|do not|never)\b",
);
final _num = RegExp(r'\d+(?:[.,]\d+)?');
final _notBetween = RegExp(
  r'(\d+(?:[.,]\d+)?)\s*(?:[\p{L}]+\s+)?degil[,\s]+(?:[\p{L}]+\s+)?(\d+(?:[.,]\d+)?)',
  unicode: true,
);
final _doseRe = RegExp(
  r'(\d+(?:[.,]\d+)?)\s?'
  r'(mg|mcg|ug|g|ml|iu|ui|tablet\w*|kapsul\w*|damla\w*|capsules?|pills?|'
  r'drops?|sasel\w*|ampul\w*)\b',
);

bool _has(String f, String p) => RegExp(p).hasMatch(f);

/// The kinds of record [text] speaks of.
Set<EditKind> editKindsOf(String text) => _kinds(foldTr(text), text);

Set<EditKind> _kinds(String f, String raw) {
  final k = <EditKind>{};
  final med = _has(
    f,
    r'\b(?:ilac\w*|takviye\w*|vitamin\w*|medication\w*|medicine\w*|'
    r'supplement\w*|hap\w*|doz\w*)\b',
  );
  if (med) k.add(EditKind.med);
  // "şu" katlanınca "su" olur: su sözcüğü ÖZGÜN metinde aranır.
  if (RegExp(
    r'(?:^|[^\p{L}])(?:su(?:yu\p{L}*)?|bardak\w*|water|glass\w*)(?:$|[^\p{L}])',
    unicode: true,
    caseSensitive: false,
  ).hasMatch(raw)) {
    k.add(EditKind.water);
  }
  if (_has(f, r'\buyku\w*|\buyu\w*|\bsleep\w*')) k.add(EditKind.sleep);
  if (_has(f, r'\bharcama\w*|\bharca\w*|\bexpense\w*|\bspent\b')) {
    k.add(EditKind.expense);
  }
  if (_has(f, r'\bmaas\w*|\bgelir\w*|\bincome\b|\bsalary\b')) {
    k.add(EditKind.income);
  }
  if (_has(f, r'ruh hal\w*|\bmoral\w*|\bmood\b')) k.add(EditKind.mood);
  if (_has(f, r'\btahlil\w*|\bhemoglobin\w*|\bkolesterol\w*|\blab\b')) {
    k.add(EditKind.lab);
  }
  // LIFE-UI-10: yaşam tarzı sözcüğü yalnız kayıt sözcüğü/ad ile silmeyi gösterir.
  if (_has(
    f,
    r'\bfilm\w*|\bdizi\w*|\bkitap\w*|\bkitab\w*|\boyun\w*|\bhobi\w*|\bmovie\w*|'
    r'\bshow\b|\bbook\w*|\bgame\w*|\bhobb\w*',
  )) {
    k.add(EditKind.lifestyle);
  }
  if (_has(f, r'\baliskanl\w*|\bhabit\w*')) k.add(EditKind.habit);
  if (_has(f, r'\bhedef\w*|\bgoal\w*')) k.add(EditKind.goal);
  if (_has(f, r'\bceyrek\w*|\bquarter\w*|\bq[1-4]\b')) k.add(EditKind.plan);
  if (_has(f, r'\bsukran\w*|\bgratitude\b|\bgrateful\b')) {
    k.add(EditKind.gratitude);
  }
  // Tür sözcüğü öncelik: alışkanlık > hedef ("uyku alışkanlığını sil",
  // "D vitamini hedefini sil").
  if (k.contains(EditKind.habit)) return {EditKind.habit};
  if (k.contains(EditKind.goal)) return {EditKind.goal};
  // "ilaç planı" / "hedef planı": plan sözcüğü tür DEĞİL (çeyrek yoksa).
  return k;
}

double? _parseNum(String s) {
  var t = s.trim();
  if (RegExp(r'^\d{1,3}(?:[. ]\d{3})+$').hasMatch(t)) {
    t = t.replaceAll(RegExp(r'[. ]'), '');
  }
  return double.tryParse(t.replaceAll(',', '.'));
}

/// [knownNames]: oturum günlüğündeki kayıt adları; cümlede adı geçen kayıt
/// (ya da kayıt/son-önceki göstergesi) yoksa ekleme cümlesindeki "sil" silme
/// sayılmaz ve uzun/ilgisiz cümleler ("ilaç listemdeki eski notları sil") aday
/// üretmez.
LocalEditIntent? parseLocalEdit(
  String text, {
  Iterable<String> knownNames = const [],
}) {
  final f = foldTr(text);
  if (f.trim().isEmpty) return null;
  final addCmd = _addWord.hasMatch(f);
  if (addCmd && !_delStrict.hasMatch(f)) return null;
  final nameHit = knownNames.any((n) {
    final k = foldTr(n).trim();
    return k.length >= 3 && f.contains(k);
  });
  if (_hardBlock.hasMatch(f) || lifeTextOther(f) || _notDelete.hasMatch(f)) {
    return null;
  }
  var kinds = _kinds(f, text);
  final isFix = _fixMark.hasMatch(f.replaceAll(RegExp(r'[.!\s]+$'), ''));
  // kaldır/remove yalnız ekleme KOMUTU yokken silme fiilidir.
  final isDel =
      (addCmd ? _delStrict : _delVerb).hasMatch(f) ||
      (_delVerbSoft.hasMatch(f) &&
          (kinds.contains(EditKind.med) || kinds.contains(EditKind.habit)));

  if (isDel) {
    if (lifeTextNegated(f) || _has(f, r'\bdegil\b|\bnot\b')) return null;
    final hasRecord =
        _recordWord.hasMatch(f) ||
        _has(f, r'\bson\b|\baz once\w*|\blast\b|\blatest\b|\bprevious\b');
    final editable = kinds.any(kEditableKinds.contains);
    final latest = _has(
      f,
      r'\bson\b|\baz once\w*|\blast\b|\blatest\b|\bprevious\b|\bekledigim|\byazdigim',
    );
    // Ekleme cümlesi: yalnız açık kayıt sözcüğü ya da kayıt adı silmeyi
    // gösterir ("Alışkanlık ekle: gereksiz dosyaları sil" ekleme yoludur).
    if (addCmd && !_recordWord.hasMatch(f) && !nameHit) return null;
    // Ad/kayıt/son göstergesi yoksa kısa ve tür sözcüklü olmalı.
    if (!hasRecord && !nameHit && !latest) {
      if (f.trim().split(RegExp(r'\s+')).length > 4) return null;
    }
    if (_bulkWord.hasMatch(f) && (hasRecord || kinds.isNotEmpty)) {
      return LocalEditIntent(
        op: EditOp.delete,
        kind: EditKind.any,
        bulk: true,
        folded: f,
      );
    }
    if (kinds.isEmpty && !hasRecord) return null;
    final lifestyleNamed = nameHit && kinds.contains(EditKind.lifestyle);
    if (kinds.isNotEmpty && !hasRecord && !editable && !lifestyleNamed) {
      // Su/uyku/harcama… sözcüğü tek başına yetmez ("su faturası hatırlatıcısı").
      return null;
    }
    final kind = kinds.isEmpty
        ? EditKind.any
        : kinds.length == 1
        ? kinds.single
        : EditKind.multi;
    return LocalEditIntent(op: EditOp.delete, kind: kind, folded: f);
  }

  if (isFix && !isDel) {
    // LIFE-UI-10: yaşam tarzı sözcüğü ('kitap', 'film') yalnız oturumda yazılmış
    // bir kaydın ADI geçiyorsa düzeltme niyetidir; eski türsüz cümleler
    // ("yanlış yazdım, 3 kitap okudum") aynı kalır.
    if (!nameHit && kinds.contains(EditKind.lifestyle)) {
      kinds = {...kinds}..remove(EditKind.lifestyle);
    }
    final nums = _num.allMatches(f).toList();
    if (nums.isEmpty) return null;
    // "yap/düzelt" salt bir komut değilse (ör. "ödev yap") tür ya da "yanlış"
    // kalıbı gerekir.
    final wrongPhrase = _has(f, r'yanlis|wrong');
    if (kinds.isEmpty && !wrongPhrase) return null;
    if (lifeTextNegated(f)) return null;
    final kind = kinds.isEmpty
        ? EditKind.any
        : kinds.length == 1
        ? kinds.single
        : EditKind.multi;
    double? n;
    final nb = _notBetween.firstMatch(f);
    if (nb != null) {
      n = _parseNum(nb.group(2)!);
    } else {
      final cleaned = f.replaceAllMapped(
        RegExp(r'\d{1,3}(?:[. ]\d{3})+(?!\d)'),
        (m) => m.group(0)!.replaceAll(RegExp(r'[. ]'), ''),
      );
      final all = _num.allMatches(cleaned).toList();
      if (all.length == 1) n = _parseNum(all.single.group(0)!);
    }
    String? dose;
    // Birden çok doz varsa YENİ olan sondakidir ("10 mg değil 5 mg yap").
    // "günde 2 tablet" sıklıktır, doz değil.
    final dms = [
      for (final m in _doseRe.allMatches(f))
        if (!RegExp(
          r'(?:gunde|haftada|her gun|daily|per day|a day)\s*$',
        ).hasMatch(f.substring(0, m.start)))
          m,
    ];
    final dm = dms.isEmpty ? null : dms.last;
    if (dm != null) {
      final unit = text.length == f.length
          ? text.substring(
              dm.start + dm.group(0)!.indexOf(dm.group(2)!),
              dm.end,
            )
          : dm.group(2)!;
      dose = '${dm.group(1)!.replaceAll(',', '.')} $unit';
    }
    return LocalEditIntent(
      op: EditOp.fix,
      kind: kind,
      newNumber: n,
      newDose: dose,
      folded: f,
    );
  }
  return null;
}

bool isEditCancel(String text) {
  final f = foldTr(text).replaceAll(RegExp(r'[.!]+$'), '').trim();
  return RegExp(
    r'^(?:iptal(?: et)?|vazgectim|vazgec|bos ver|hayir|cancel|never ?mind|no)$',
  ).hasMatch(f);
}

/// Aday listesine verilen yanıt: numara ("2", "2.") ya da tam bir etiket adı.
/// Birden çok etiket eşleşirse ya da hiçbiri eşleşmezse null (TAHMİN YOK).
int? pickEditChoice(String text, List<String> labels) {
  final f = foldTr(text).trim();
  final m = RegExp(
    r'^(\d{1,2})\s*(?:\.|\.?\s*(?:numara\w*|nolu|no|st|nd|rd|th))?$',
  ).firstMatch(f);
  if (m != null) {
    final i = int.parse(m.group(1)!) - 1;
    return i >= 0 && i < labels.length ? i : null;
  }
  // Ad yanıtı kısa ve fiilsiz olmalı; fiil/olumsuz/sayı içeren cümle seçim
  // DEĞİL, yeni bir mesajdır ("omega'yı silme", "dozunu 2000 yap").
  if (f.split(RegExp(r'\s+')).length > 4 ||
      RegExp(
        r"\d|\?|\w*(?:sil|yap|duzelt|ekle|kaldir|birak|degistir|guncelle)\w*|"
        r"degil|istem\w*|\b(?:not|no|delete|remove|make|fix|change|don'?t)\b",
      ).hasMatch(f)) {
    return null;
  }
  final hits = <int>[];
  for (var i = 0; i < labels.length; i++) {
    final l = foldTr(labels[i]).trim();
    if (l.length >= 3 && f.contains(l)) hits.add(i);
  }
  return hits.length == 1 ? hits.single : null;
}
