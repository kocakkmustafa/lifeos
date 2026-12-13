// LIFE-226 bekçi taraması: `lib/` kaynağından, "yerel veri var mı" denetiminin
// içeriğe göre saydığı iki Hive kutusuna (`app_meta`, `secure_settings`)
// YAZILAN anahtarları türetir. Sınıflandırma listesi elle değil koddan
// doğrulanır: kodda yazılan her anahtar bilerek sistem YA DA kullanıcı olarak
// sınıflanmış olmalı.
//
// Bu dosya tarama işlevlerini tutar; sentetik kaynakla her kaçağı yakalayan
// küçük testler `meta_write_scanner_test.dart`ta, gerçek `lib/` üzerindeki
// bekçi `app_meta_keys_guard_test.dart`tadır.
//
// Bilinen sınır: kutuyu DEĞİŞKEN adla açan kod (ör. `Hive.openBox(name)`,
// `EncryptedBoxOpener`) taranamaz; kutu adı literal ya da `const` olarak
// çözülemiyorsa o çağrı kutu çıkışı sayılmaz. Tarama düzenli (`dart format`lı)
// kaynak varsayar ve yorumları siler.

/// Tarama sonucu.
class WriteScan {
  /// Anahtar → onu yazan dosyalar (üst düzey / düz anahtarlar).
  final Map<String, Set<String>> found = {};

  /// Kapsam diliminde (`writeScopedMeta`/`updateScopedMeta`) yazılan anahtarlar.
  final Map<String, Set<String>> foundScoped = {};

  /// Harita/anahtar değişkenle verilen (dolaylı) çağrı yerleri.
  final Set<String> indirect = {};

  /// Dolaylı olup yeni anahtar türetilemeyenler (incelenmiş listede olmalı).
  final Set<String> noNewKeys = {};

  /// Çözülemeyen anahtar / öğe / çağrı biçimi. Boş olmalı.
  final Set<String> unresolved = {};
}

/// Satır ve blok yorumlarını (tırnak dışı) siler; satır sonları kalır.
String stripComments(String text) {
  final out = StringBuffer();
  String? quote;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quote != null) {
      out.write(c);
      if (c == r'\' && i + 1 < text.length) {
        out.write(text[i + 1]);
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == '/' && i + 1 < text.length) {
      if (text[i + 1] == '/') {
        final nl = text.indexOf('\n', i);
        if (nl < 0) break;
        i = nl - 1;
        continue;
      }
      if (text[i + 1] == '*') {
        final end = text.indexOf('*/', i + 2);
        if (end < 0) break;
        i = end + 1;
        continue;
      }
    }
    if (c == "'" || c == '"') quote = c;
    out.write(c);
  }
  return out.toString();
}

/// `const` dizge sabitleri: önce çağıran DOSYADAKİ, yoksa bütün `lib/`dekiler.
class ConstTable {
  ConstTable._(this._byFile, this._global, this._imports, this._sets);

  factory ConstTable.from(Map<String, String> sources) {
    final byFile = <String, Map<String, Set<String>>>{};
    // `const Set<String> ad = {…}` kümeleri: dosya → `Sınıf.ad` → ham ögeler.
    final sets = <String, Map<String, List<String>>>{};
    final setRe = RegExp(
      r'const\s+(?:Set<[^>]*>\s+)?(\w+)\s*=\s*(?:<[^{};=]*>)?\s*\{',
    );
    final classRe = RegExp(r'\bclass\s+(\w+)');
    final global = <String, Set<String>>{};
    final imports = <String, Set<String>>{};
    final re = RegExp(
      r'''const\s+(?:String\s+)?(\w+)\s*=\s*(?:'([^'$]*)'|"([^"$]*)")''',
    );
    // Dosyanın DOĞRUDAN içe aldığı kaynak dosyalar (`package:lifeos/…` ve göreli
    // yollar): başka dosyada tanımlı sabit, yalnız içe alınıyorsa çözülür.
    final importRe = RegExp(
      r'''^\s*import\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    for (final e in sources.entries) {
      for (final m in importRe.allMatches(e.value)) {
        final target = _importTarget(e.key, m.group(1)!);
        if (target != null && sources.containsKey(target)) {
          imports.putIfAbsent(e.key, () => <String>{}).add(target);
        }
      }
    }
    for (final e in sources.entries) {
      final clean = stripComments(e.value);
      final classes = classRe.allMatches(clean).toList();
      for (final m in setRe.allMatches(clean)) {
        final body = _balanced(clean, m.end - 1);
        if (body == null) continue;
        final owner = classes.where((c) => c.start < m.start).lastOrNull;
        sets.putIfAbsent(
          e.key,
          () => <String, List<String>>{},
        )['${owner?.group(1) ?? ''}.${m.group(1)!}'] = [
          for (final item in _topLevel(body))
            if (item.trim().isNotEmpty) item.trim(),
        ];
      }
    }
    for (final e in sources.entries) {
      for (final m in re.allMatches(stripComments(e.value))) {
        final value = m.group(2) ?? m.group(3)!;
        byFile
            .putIfAbsent(e.key, () => <String, Set<String>>{})
            .putIfAbsent(m.group(1)!, () => <String>{})
            .add(value);
        global.putIfAbsent(m.group(1)!, () => <String>{}).add(value);
      }
    }
    return ConstTable._(byFile, global, imports, sets);
  }

  final Map<String, Map<String, Set<String>>> _byFile;
  final Map<String, Set<String>> _global;
  final Map<String, Set<String>> _imports;
  final Map<String, Map<String, List<String>>> _sets;

  /// `...Sınıf.ad` yayılımı: [file]ın kendi ya da DOĞRUDAN içe aldığı
  /// dosyalardaki `const Set<String> ad = {…}` kümesi; ögeleri dizge/sabit ya
  /// da (iç içe) başka `...Sınıf.ad` yayılımı olabilir ve tanımlandığı dosyada
  /// çözülür. Bulunamayan, sınıfsız ya da çözülemeyen her öge → null. Aynı
  /// `Sınıf.ad` birden çok adaya (kendi + içe alınan dosyalar) çıkarsa hangisi
  /// olduğu bilinemez → null (birini seçip yanlış yeşil vermez).
  Set<String>? resolveSpread(String file, String expr, {int depth = 0}) {
    if (depth > 8 || !RegExp(r'^\w+\.\w+$').hasMatch(expr)) return null;
    final candidates = [
      for (final f in {file, ...?_imports[file]})
        if (_sets[f]?[expr] != null) f,
    ];
    if (candidates.length != 1) return null;
    for (final f in candidates) {
      final items = _sets[f]![expr]!;
      final out = <String>{};
      for (final item in items) {
        final Set<String>? v;
        if (item.startsWith('...')) {
          v = resolveSpread(f, item.substring(3).trim(), depth: depth + 1);
        } else if (RegExp(r'^\w+$').hasMatch(item) ||
            RegExp(r'''^(?:'[^'$]*'|"[^"$]*")$''').hasMatch(item)) {
          v = resolveKey(f, item, this, fileOnly: true);
        } else {
          v = null;
        }
        if (v == null) return null;
        out.addAll(v);
      }
      return out;
    }
    return null;
  }

  /// `package:lifeos/a/b.dart` → `lib/a/b.dart`; göreli yol çağıran dosyaya
  /// göre çözülür. Başka paket / `dart:` → null.
  static String? _importTarget(String from, String uri) {
    if (uri.startsWith('package:lifeos/')) {
      return 'lib/${uri.substring('package:lifeos/'.length)}';
    }
    if (uri.contains(':')) return null;
    final parts = from.split('/')..removeLast();
    for (final seg in uri.split('/')) {
      if (seg == '..') {
        if (parts.isEmpty) return null;
        parts.removeLast();
      } else if (seg != '.' && seg.isNotEmpty) {
        parts.add(seg);
      }
    }
    return parts.join('/');
  }

  /// [fileOnly]: yalnız çağıran dosyadaki sabit ile çağıranın DOĞRUDAN içe
  /// aldığı dosyalardaki sabit sayılır (`key` gibi genel adlar içe alınmamış
  /// ilgisiz bir dosyadaki sabitle YANLIŞ çözülmesin). Bu sayede
  /// `sync_service.dart`ın içe aldığı `kResyncBackupMetaKey` çözülür.
  Set<String>? resolve(String file, String ident, {bool fileOnly = false}) {
    final own = _byFile[file]?[ident];
    if (own != null) return own;
    if (!fileOnly) return _global[ident];
    final found = <String>{};
    for (final imp in _imports[file] ?? const <String>{}) {
      final v = _byFile[imp]?[ident];
      if (v != null) found.addAll(v);
    }
    return found.isEmpty ? null : found;
  }
}

/// `'lit'` ya da `SABİT` ifadesini anahtar değer(ler)ine çözer; çözülemezse null.
Set<String>? resolveKey(
  String file,
  String raw,
  ConstTable consts, {
  bool fileOnly = false,
}) {
  final lit = RegExp(r'''^(?:'([^'$]*)'|"([^"$]*)")$''').firstMatch(raw);
  if (lit != null) return {lit.group(1) ?? lit.group(2)!};
  if (RegExp(r'^\w+$').hasMatch(raw)) {
    return consts.resolve(file, raw, fileOnly: fileOnly);
  }
  return null;
}

/// `app_meta` yazıcıları: `writeAppMeta(harita)`, `writeScopedMeta(harita)`,
/// `updateScopedMeta(harita)`.
const Set<String> appMetaWriters = {
  'writeAppMeta',
  'writeScopedMeta',
  'updateScopedMeta',
};

/// Taranmakta olan dosyanın (yorumsuz) tam metni; `for (x in SABİT_KÜME)`
/// ögesinin kümesi sınıf düzeyinde, yani yöntem kapsamının dışında durur.
String _fileText = '';

/// Harita alan yazıcıları taraması (`app_meta`).
///
/// Doğrudan harita literalinin her üst düzey anahtarı toplanır; koşullu ögeler
/// (`if (c) 'k': v`, `if (c) ...{'k': v}`), yayılımlar (`...{...}`,
/// `...(c ? {...} : {...})`) ve `for` ögeleri dahildir (`for (final k in
/// SABİT_KÜME) k: …` kümenin elemanlarına açılır). Haritası değişkenle verilen
/// çağrıda o değişkenin AYNI dosyadaki `x['k'] =`, `x = {...}`, `x.addAll({...})`,
/// `x.putIfAbsent('k', …)`, `x.update('k', …)` yazımları türetilir; literal
/// olmayan `addAll`/yayılım `unresolved` olur. `...x` yayılımı (mevcut haritanın
/// kopyası) yalnız çağrıyı saran İŞLEVİN içindeki `x` yazımlarından türetilir.
WriteScan scanMapWriters(
  Map<String, String> sources,
  ConstTable consts, {
  Set<String> writers = appMetaWriters,
}) {
  final scan = WriteScan();
  for (final entry in sources.entries) {
    final file = entry.key;
    final text = stripComments(entry.value);
    _fileText = text;
    for (final writer in writers) {
      for (final m in RegExp('\\b$writer\\s*\\(').allMatches(text)) {
        if (_isDeclaration(text, m.start)) continue;
        final arg = _balanced(text, m.end - 1);
        if (arg == null) {
          scan.unresolved.add('$file::$writer(<parantez dengesiz>)');
          continue;
        }
        final target = writer == 'writeAppMeta' ? scan.found : scan.foundScoped;
        final parts = _topLevel(arg);
        final first = parts.first.trim();
        final literal = _mapLiteralBody(first);
        final keys = <String>[];
        final problems = <String>[];
        if (literal != null) {
          _mapItemKeys(_enclosingScope(text, m.start), literal, keys, problems);
          _record(scan, file, '$writer(...)', keys, problems, target, consts);
          continue;
        }
        final site = '$file::$writer(${arg.trim()})';
        scan.indirect.add(site);
        if (parts.length != 1 || !RegExp(r'^\w+$').hasMatch(first)) {
          scan.unresolved.add(site);
          continue;
        }
        _deriveFromVariable(text, first, keys, problems);
        _record(scan, file, '$writer($first)', keys, problems, target, consts);
        if (keys.isEmpty && problems.isEmpty) scan.noNewKeys.add(site);
      }
    }
  }
  return scan;
}

/// Anahtar yazıcıları taraması (`secure_settings`): `writeSecureSetting(anahtar,
/// değer)` ve `FailureJournal._writeRaw(anahtar, değer)`. Anahtar literal ya da
/// aynı dosyadaki `const` olmalı; değer `null` ise (silme) anahtar yazılmaz
/// sayılır; anahtar değişkense dolaylıdır ve `noNewKeys`e düşer (incelenmiş
/// listede olmalı).
WriteScan scanKeyWriters(
  Map<String, String> sources,
  ConstTable consts, {
  required Set<String> writers,
}) {
  final scan = WriteScan();
  for (final entry in sources.entries) {
    final file = entry.key;
    final text = stripComments(entry.value);
    for (final writer in writers) {
      for (final m in RegExp('\\b$writer\\s*\\(').allMatches(text)) {
        if (_isDeclaration(text, m.start)) continue;
        final arg = _balanced(text, m.end - 1);
        if (arg == null) {
          scan.unresolved.add('$file::$writer(<parantez dengesiz>)');
          continue;
        }
        final parts = _topLevel(arg);
        if (parts.length >= 2 && parts[1].trim() == 'null') continue;
        final first = parts.first.trim();
        final keys = resolveKey(file, first, consts, fileOnly: true);
        if (keys != null) {
          for (final k in keys) {
            scan.found.putIfAbsent(k, () => <String>{}).add(file);
          }
          continue;
        }
        final site = '$file::$writer($first)';
        scan.indirect.add(site);
        if (RegExp(r'^\w+$').hasMatch(first)) {
          scan.noNewKeys.add(site);
        } else {
          scan.unresolved.add(site);
        }
      }
    }
  }
  return scan;
}

/// Bir kutuya ([boxName]) yazan ÇIKIŞLAR ve kutuya erişim noktaları:
///  * `Hive.box/openBox/lazyBox/openLazyBox(<ad>)` çağrısı, `<ad>` literal ya da
///    `const` olarak [boxName]e çözülüyorsa `dosya:Hive.<işlev>(<boxName>)`;
///  * o çağrının sonucuna verilen takma ad (`get _metaBox => Hive.box…`,
///    `final b = Hive.box…`) üstünden ya da doğrudan zincirle (`Hive.box(…).put`)
///    yazma yöntemleri `dosya:<yöntem>`.
/// Sonuç sıralı listedir; aynı dosya+yöntem birden çok yazımda birden çok kez çıkar.
List<String> boxExits(
  Map<String, String> sources,
  ConstTable consts,
  String boxName,
) {
  const writes = 'put|putAll|putAt|add|addAll|delete|deleteAt|deleteAll|clear';
  final out = <String>[];
  final open = RegExp(
    r'Hive\s*\.\s*(box|openBox|lazyBox|openLazyBox)\s*(?:<[^()]*>)?\s*\(',
  );
  for (final entry in sources.entries) {
    final file = entry.key;
    final text = stripComments(entry.value);
    final aliases = <String>{};
    for (final m in open.allMatches(text)) {
      final arg = _balanced(text, m.end - 1);
      if (arg == null) continue;
      final name = resolveKey(file, _topLevel(arg).first.trim(), consts);
      if (name == null || !name.contains(boxName)) continue;
      out.add('$file:Hive.${m.group(1)}($boxName)');
      // Takma ad: `... name => Hive.box...(` ya da `... name = [await] Hive...(`.
      final head = text.substring(
        (m.start - 80).clamp(0, text.length),
        m.start,
      );
      final alias = RegExp(
        r'(\w+)\s*(?:=>|=)\s*(?:await\s+)?$',
      ).firstMatch(head);
      if (alias != null) aliases.add(alias.group(1)!);
      // Doğrudan zincir: `Hive.box(...).put(`.
      final afterIdx = m.end - 1 + arg.length + 2;
      final tail = afterIdx <= text.length ? text.substring(afterIdx) : '';
      final chained = RegExp('^\\s*\\.\\s*($writes)\\s*\\(').firstMatch(tail);
      if (chained != null) out.add('$file:${chained.group(1)}');
    }
    for (final alias in aliases) {
      for (final w in RegExp(
        '\\b${RegExp.escape(alias)}\\s*\\.\\s*($writes)\\s*\\(',
      ).allMatches(text)) {
        out.add('$file:${w.group(1)}');
      }
    }
  }
  return out..sort();
}

// ── ayrıştırma yardımcıları ────────────────────────────────────────────────

/// Bildirim mi (`static Future<void> writeAppMeta(Map<…> data)`), çağrı mı?
/// Yalnız adın HEMEN önündeki dönüş türü bildirim sayılır: `Future<void> f() =>
/// writeAppMeta({...})` gibi satır içi çağrılar bildirim DEĞİLDİR.
bool _isDeclaration(String text, int nameStart) {
  final before = text.substring(
    (nameStart - 30).clamp(0, text.length),
    nameStart,
  );
  return RegExp(r'(?:Future<void>|void)\s+$').hasMatch(before);
}

/// [pos] konumunu içeren İŞLEVİN gövdesi (sınıf üyesi için yöntem gövdesi,
/// üst düzey işlev için işlev gövdesi); bulunamazsa bütün dosya. Aynı adlı
/// yerel değişkenlerin (`meta`, `data`) başka işlevlerle karışmaması için
/// yayılan değişkenlerin yazımları yalnız bu kapsamda aranır. [text] yorumsuz
/// olmalı.
String _enclosingScope(String text, int pos) {
  final stack = <int>[];
  final closes = <int, int>{};
  String? quote;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '{') {
      stack.add(i);
    } else if (c == '}' && stack.isNotEmpty) {
      closes[stack.removeLast()] = i;
    }
  }
  final enclosing = [
    for (final open in closes.keys.toList()..sort())
      if (open < pos && closes[open]! > pos) open,
  ];
  if (enclosing.isEmpty) return text;
  var pick = enclosing.first;
  final decl = text.substring((pick - 120).clamp(0, pick), pick);
  if (enclosing.length > 1 &&
      RegExp(r'\b(?:class|mixin|extension|enum)\b[^{;]*$').hasMatch(decl)) {
    pick = enclosing[1];
  }
  return text.substring(pick, closes[pick]! + 1);
}

/// `{...}` ya da `<T>{...}` ise harita literalinin iç metni; değilse null.
String? _mapLiteralBody(String expr) {
  final m = RegExp(r'^(?:<[^{}]*>)?\s*\{').firstMatch(expr);
  if (m == null) return null;
  final body = _balanced(expr, m.end - 1);
  if (body == null) return null;
  // Literalin dışında kalan bir şey (ör. `{...}.entries`) varsa literal DEĞİL.
  final consumed = m.end - 1 + body.length + 2;
  return expr.substring(consumed).trim().isEmpty ? body : null;
}

/// `const [Set<String>] ad = {'a', 'b'}` sabit kümesinin elemanları (ham
/// literal ifadeleri); [_fileText]te yoksa ya da literal değilse null.
List<String>? _constSetLiterals(String ident) {
  final m = RegExp(
    'const\\s+(?:Set<[^>]*>\\s+)?${RegExp.escape(ident)}\\s*=\\s*(?:<[^{};=]*>)?\\s*\\{',
  ).firstMatch(_fileText);
  if (m == null) return null;
  final body = _balanced(_fileText, m.end - 1);
  if (body == null) return null;
  return [
    for (final item in _topLevel(body))
      if (item.trim().isNotEmpty) item.trim(),
  ];
}

void _record(
  WriteScan scan,
  String file,
  String site,
  List<String> keys,
  List<String> problems,
  Map<String, Set<String>> target,
  ConstTable consts,
) {
  for (final raw in keys) {
    final resolved = raw.startsWith('...')
        ? consts.resolveSpread(file, raw.substring(3).trim())
        : resolveKey(file, raw, consts, fileOnly: true);
    if (resolved == null) {
      scan.unresolved.add('$file::$site [anahtar: $raw]');
    } else {
      for (final k in resolved) {
        target.putIfAbsent(k, () => <String>{}).add(file);
      }
    }
  }
  for (final p in problems) {
    scan.unresolved.add('$file::$site [öge: $p]');
  }
}

void _mapItemKeys(
  String scope,
  String body,
  List<String> keys,
  List<String> problems,
) {
  for (final item in _topLevel(body)) {
    final e = item.trim();
    if (e.isNotEmpty) _itemKeys(scope, e, keys, problems);
  }
}

/// Tek harita ögesi: `'k': v`, `if (c) ögesi [else ögesi]`, `for (…) ögesi`,
/// `...harita`, `...?harita`, `...(c ? {..} : {..})`. [scope]: ögenin geçtiği
/// işlev (yayılan değişkenin yazımları oradan türetilir).
void _itemKeys(
  String scope,
  String e,
  List<String> keys,
  List<String> problems,
) {
  final cond = RegExp(r'^(if|for)\s*\(').firstMatch(e);
  if (cond != null) {
    final inner = _balanced(e, cond.end - 1);
    if (inner == null) {
      problems.add(e);
      return;
    }
    final rest = e.substring(cond.end - 1 + inner.length + 2).trim();
    final sub = <String>[];
    for (final part in _splitElse(rest)) {
      _itemKeys(scope, part.trim(), sub, problems);
    }
    // `for (final k in SABİT_KÜME) k: …`: anahtar döngü değişkeniyse kümenin
    // elemanlarına açılır.
    final loop = cond.group(1) == 'for'
        ? RegExp(
            r'^(?:final\s+|var\s+)?(\w+)\s+in\s+(\w+)\s*$',
          ).firstMatch(inner.trim())
        : null;
    final elements = loop == null ? null : _constSetLiterals(loop.group(2)!);
    for (final k in sub) {
      if (loop != null && elements != null && k == loop.group(1)) {
        keys.addAll(elements);
      } else {
        keys.add(k);
      }
    }
    return;
  }
  if (e.startsWith('...')) {
    final expr = e.substring(3).replaceFirst(RegExp(r'^\?'), '').trim();
    final maps = _mapLiterals(expr);
    if (maps.isNotEmpty) {
      for (final body in maps) {
        _mapItemKeys(scope, body, keys, problems);
      }
      return;
    }
    // `...meta`: mevcut bir haritanın kopyası. Anahtarları, o değişkenin AYNI
    // işlevdeki yazımlarından türetilir (okunan kutudan gelen eski anahtarlar
    // zaten daha önceki yazımlarda görünür); değişken değilse (`...f()`,
    // `...a.b`) türetilemez → incelenmeli.
    if (RegExp(r'^\w+$').hasMatch(expr)) {
      _deriveFromVariable(scope, expr, keys, problems);
    } else if (!RegExp(
      r'^(?:HiveService\s*\.\s*)?readAppMeta\s*\(\s*\)$',
    ).hasMatch(expr)) {
      problems.add('...$expr');
    }
    // `...readAppMeta()`: kutudaki mevcut haritanın kopyası; anahtarları daha
    // önceki yazımlarda görünür (yeni anahtar getirmez).
    return;
  }
  final colon = _firstTopLevelColon(e);
  if (colon < 0) {
    problems.add(e);
    return;
  }
  keys.add(e.substring(0, colon).trim());
}

/// `…if (c) X else Y` gövdesini üst düzey `else` ile ikiye böler.
List<String> _splitElse(String rest) {
  var depth = 0;
  String? quote;
  for (var i = 0; i < rest.length; i++) {
    final c = rest[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
    } else if (depth == 0 &&
        rest.startsWith('else', i) &&
        (i == 0 || !RegExp(r'\w').hasMatch(rest[i - 1])) &&
        (i + 4 >= rest.length || !RegExp(r'\w').hasMatch(rest[i + 4]))) {
      return [rest.substring(0, i), rest.substring(i + 4)];
    }
  }
  return [rest];
}

/// İfade içindeki harita literallerinin iç metinleri (tırnak dışı `{`ler).
List<String> _mapLiterals(String expr) {
  final out = <String>[];
  String? quote;
  for (var i = 0; i < expr.length; i++) {
    final c = expr[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '{') {
      final inner = _balanced(expr, i);
      if (inner == null) break;
      out.add(inner);
      i += inner.length + 1;
    }
  }
  return out;
}

/// Türetilmekte olan değişkenler (`x = {...x, 'k': v}` kendini yayarsa sonsuz
/// özyineleme olmasın).
final Set<String> _deriving = <String>{};

/// Değişkenle verilen haritanın [text] içindeki yazımlarından anahtar türetir.
void _deriveFromVariable(
  String text,
  String v,
  List<String> keys,
  List<String> problems,
) {
  if (!_deriving.add(v)) return;
  try {
    _deriveFromVariableBody(text, v, keys, problems);
  } finally {
    _deriving.remove(v);
  }
}

void _deriveFromVariableBody(
  String text,
  String v,
  List<String> keys,
  List<String> problems,
) {
  final q = RegExp.escape(v);
  for (final a in RegExp(
    '\\b$q\\s*\\[\\s*([^\\]]+?)\\s*\\]\\s*=(?!=)',
  ).allMatches(text)) {
    keys.add(a.group(1)!);
  }
  for (final a in RegExp(
    '\\b$q\\s*=\\s*(?:<[^{};=]*>)?\\s*\\{',
  ).allMatches(text)) {
    final body = _balanced(text, a.end - 1);
    if (body != null) {
      _mapItemKeys(_enclosingScope(text, a.start), body, keys, problems);
    }
  }
  for (final a in RegExp(
    '\\b$q\\s*\\.{1,2}\\s*addAll\\s*\\(',
  ).allMatches(text)) {
    final arg = _balanced(text, a.end - 1);
    final literal = arg == null ? null : _mapLiteralBody(arg.trim());
    if (literal == null) {
      problems.add('$v.addAll(${arg?.trim()})');
    } else {
      _mapItemKeys(_enclosingScope(text, a.start), literal, keys, problems);
    }
  }
  for (final a in RegExp(
    '\\b$q\\s*\\.{1,2}\\s*(?:putIfAbsent|update)\\s*\\(',
  ).allMatches(text)) {
    final arg = _balanced(text, a.end - 1);
    if (arg == null) {
      problems.add('$v.putIfAbsent/update(<dengesiz>)');
    } else {
      keys.add(_topLevel(arg).first.trim());
    }
  }
  for (final a in RegExp(
    '\\b$q\\s*\\.{1,2}\\s*(addEntries|updateAll|setAll)\\s*\\(',
  ).allMatches(text)) {
    problems.add('$v.${a.group(1)}(...)');
  }
}

/// `text[open]` bir '(' / '{' / '[' ise eşleşen kapanışa kadar olan iç metni
/// döndürür; dengesizse null.
String? _balanced(String text, int open) {
  var depth = 0;
  String? quote;
  for (var i = open; i < text.length; i++) {
    final c = text[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
      if (depth == 0) return text.substring(open + 1, i);
    }
  }
  return null;
}

/// Üst düzey virgüllerle böler (parantez/tırnak/tip argümanı içindekiler
/// bölünmez). Tip argümanı (`<String, int>{}`, `Map<String, int>`): `<`,
/// ya bir tanımlayıcıya bitişik (`Map<`) ya da `:`/`,`/`(`/`[`/`{`ten sonra
/// (yazım düzenli, `dart format`lı: karşılaştırma `a < b` boşluklu yazılır)
/// geliyorsa açılır; `=>` içindeki `>` kapatmaz.
List<String> _topLevel(String body) {
  final out = <String>[];
  var depth = 0;
  var generic = 0;
  String? quote;
  var start = 0;
  for (var i = 0; i < body.length; i++) {
    final c = body[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '<') {
      var j = i - 1;
      while (j >= 0 && body[j] == ' ') {
        j--;
      }
      final prev = j >= 0 ? body[j] : ',';
      final glued = i > 0 && RegExp(r'\w').hasMatch(body[i - 1]);
      if (glued || ':,([{'.contains(prev)) generic++;
    } else if (c == '>' && generic > 0 && (i == 0 || body[i - 1] != '=')) {
      generic--;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
    } else if (c == ',' && depth == 0 && generic == 0) {
      out.add(body.substring(start, i));
      start = i + 1;
    }
  }
  out.add(body.substring(start));
  return out;
}

int _firstTopLevelColon(String e) {
  var depth = 0;
  String? quote;
  for (var i = 0; i < e.length; i++) {
    final c = e[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
    } else if (c == ':' && depth == 0) {
      return i;
    }
  }
  return -1;
}
