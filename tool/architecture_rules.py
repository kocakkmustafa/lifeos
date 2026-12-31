#!/usr/bin/env python3
"""LIFE-149 — mimari kapı kapsamı (LIFE-072 öneri 6, K-88).

`tool/architecture_check.sh` yalnız domain -> data/Drift/_impl bakıyordu. Bu betik lib/ import grafiğinden
katman kurallarını denetler:

  DOM-CORE     domain      -> core
  DOM-UP       domain      -> application | features | shared | app
  APP-PRES     application -> features sunum katmanı (presentation/screens/widgets/*_screen.dart)
  APP-UP       application -> app
  CORE-FEAT    core        -> features
  CORE-APP     core        -> app
  DATA-FEAT    data        -> features
  DATA-APP     data        -> app
  SHARED-FEAT  shared      -> features
  PRES-STORE   sunum       -> drift/hive paketleri, core/database, data/database
  CYCLE        features arası döngü (özellik düzeyi, SCC); yalnız YENİ üye engellenir, mevcut döngü raporlanır
  SIZE         dosya boyutu tavanı (SIZE_CEILING satır; üretilmiş kod hariç)
  GATE-HIVE    (LIFE-099 M1) kayıt yazan HiveService API'sine yazma kapısı dışından çağrı; dosya başına SAYI
  GATE-DRIFT   (LIFE-099 M1) kayıt tablosuna doğrudan Drift into/update/delete; dosya başına SAYI
  GATE-BOX     (L2-048) Hive kutusuna (OwnedBox/OwnedView dahil) doğrudan yazım; kutu açandan izlenir. put ailesi her
               alıcıda sayılır; dosya başına SAYI
  GATE-LIST    (L2-048) tabandaki her GATE-* satırı ve kapı dışı her `records` yazıcısı tool/gate_writers.tsv'de
               gerekçe + satır/takip ile durur; listede karşılığı olmayan satır da kırar (tabana yazılamaz)
               M1 yalnız lib/domain/write_gate/**, lib/data/** (yürütücü/repository) ve hive_service.dart'ın
               kendisine izin verir. Sayı kuralları (SIZE gibi): taban sayısı aşılırsa ya da tabanda olmayan
               dosyada çıkarsa YENİ ihlal; sayı düşünce "giderildi" notu, taban elle küçültülür.

Mevcut ihlaller TABAN dosyasındadır (tool/architecture_baseline.tsv); YENİ ihlal kapıyı kırar. Taban yalnız
küçülebilir: bir ihlal giderilince satırı silin (`--update-baseline` yeniden yazar; PR farkında görünür, gözden geçirilir).
Sayı kuralı (SIZE, GATE-*) ve CYCLE olmayan bir taban satırı (katman kuralları, EMPTY-CATCH, GATE-EXEMPT) artık
karşılık bulmazsa BASELINE-STALE kapıyı kırar: giderilen istisna aynı değişiklikte silinir. Sayı kurallarında düşüş
yalnız "giderildi" notudur; tabandaki döngünün küçülmesi ya da kaybolması sessizdir.
Yeni kural eklemek için RULES listesine satır ekleyin (örn. LIFE-101 tek kayıt defteri katmanı). Yeni bir üst
klasör (lib/<yeni>/) kuralda kullanılacaksa LAYERS kümesine de eklenmeli; yoksa layer() onu "root" sayar.
Boyut tabanı kendiliğinden sıkılaşmaz: dosya küçülünce "giderildi" notu çıkar, tabandaki sayıyı elle düşürün.

Kullanım:
  python3 tool/architecture_rules.py              # --check: yeni ihlal varsa çıkış 1
  python3 tool/architecture_rules.py --report     # sayılar ve döngüler, hiç başarısız olmaz
  python3 tool/architecture_rules.py --update-baseline
Seçenekler: --root <depo kökü> · --baseline <dosya> (testler için)

Yalnız Python standart kütüphanesi. Depoya yazmaz (yalnız --update-baseline taban dosyasını yazar).
"""
import argparse
import os
import posixpath
import re
import sys

SIZE_CEILING = 1500
GENERATED_SUFFIXES = (".g.dart", ".freezed.dart", ".gr.dart", ".mocks.dart")
GENERATED_PREFIXES = ("l10n/app_localizations",)
LAYERS = {"app", "application", "config", "core", "data", "domain", "features", "l10n", "shared"}
STORE_PACKAGES = {"drift", "drift_flutter", "hive", "hive_ce", "hive_ce_flutter", "hive_flutter", "sqlite3"}
STORE_PATH_PREFIXES = ("core/database/", "data/database/")
DIRECTIVE_RE = re.compile(r"""^\s*(?:import|export)\s+(['"])([^'"]+)\1""", re.M)
PRESENTATION_DIRS = ("/presentation/", "/screens/", "/widgets/", "/pages/")
PRESENTATION_SUFFIXES = ("_screen.dart", "_page.dart", "_sheet.dart")


def layer(path):
    head = path.split("/", 1)[0]
    return head if head in LAYERS else "root"


def is_presentation(path):
    p = "/" + path
    return path.startswith("features/") and (
        any(d in p for d in PRESENTATION_DIRS) or path.endswith(PRESENTATION_SUFFIXES)
    )


def feature_of(path):
    parts = path.split("/")
    return parts[1] if len(parts) > 2 and parts[0] == "features" else None


# (kural kimliği, açıklama, koşul(src_yol, tür, hedef))  tür: "lib" | "pkg"; pkg için hedef paket adıdır.
def _lib(kind):
    return kind == "lib"


RULES = [
    ("DOM-CORE", "domain -> core",
     lambda s, k, t: layer(s) == "domain" and _lib(k) and layer(t) == "core"),
    ("DOM-UP", "domain -> application|features|shared|app",
     lambda s, k, t: layer(s) == "domain" and _lib(k) and layer(t) in ("application", "features", "shared", "app")),
    ("APP-PRES", "application -> features sunum katmanı",
     lambda s, k, t: layer(s) == "application" and _lib(k) and layer(t) == "features" and is_presentation(t)),
    ("APP-UP", "application -> app",
     lambda s, k, t: layer(s) == "application" and _lib(k) and layer(t) == "app"),
    ("CORE-FEAT", "core -> features",
     lambda s, k, t: layer(s) == "core" and _lib(k) and layer(t) == "features"),
    ("CORE-APP", "core -> app",
     lambda s, k, t: layer(s) == "core" and _lib(k) and layer(t) == "app"),
    ("DATA-FEAT", "data -> features",
     lambda s, k, t: layer(s) == "data" and _lib(k) and layer(t) == "features"),
    ("DATA-APP", "data -> app",
     lambda s, k, t: layer(s) == "data" and _lib(k) and layer(t) == "app"),
    ("SHARED-FEAT", "shared -> features",
     lambda s, k, t: layer(s) == "shared" and _lib(k) and layer(t) == "features"),
    ("PRES-STORE", "sunum -> drift/hive/core.database/data.database",
     lambda s, k, t: is_presentation(s)
     and ((k == "pkg" and t in STORE_PACKAGES) or (_lib(k) and t.startswith(STORE_PATH_PREFIXES)))),
]
RULE_IDS = [r[0] for r in RULES] + ["EMPTY-CATCH", "CYCLE", "SIZE", "GATE-HIVE", "GATE-DRIFT", "GATE-BOX", "GATE-EXEMPT"]

# LIFE-099 M1 — tek yazma kapısı. Çağrı SAYISI dosya başına sayılır (satır:sayı değil; kayma taban kırmasın).
# İzinli çağıranlar (kapı ve yürütücüleri): lib/domain/write_gate/**, lib/data/** (repository/yürütücü),
# hive_service.dart'ın kendisi. Kural, write_gate klasörünün varlığına bağlı değildir.
GATE_ALLOWED_PREFIXES = ("domain/write_gate/", "data/")
# Açık, dar dosya muafiyeti (sınıf: göç/kopya ve toplu sıfırlama; kayıt API'si değil, tablo-bağımsız kopya/silme):
#   core/database/encrypted_db_migrator.dart, core/migration/migration_copier.dart  (veritabanı göçü: tüm tabloları
#     `target.batch/customStatement` ile kopyalar; kayıt başına yazım değil)
#   core/integrity/secure_wipe_service.dart  (güvenli sıfırlama; yalnız wipeAllDeviceBoxes çağırır, kayıt API'si yok)
GATE_ALLOWED_FILES = {
    "core/storage/hive_service.dart",
    "core/database/encrypted_db_migrator.dart",
    "core/migration/migration_copier.dart",
    "core/integrity/secure_wipe_service.dart",
}
# LIFE-099c2f1 — adıyla yazılı kapı muafiyetleri (karar 2026-12-16 10:00). İzin listesi DEĞİLDİR:
# sayımı bastırmaz, dosyalar GATE-HIVE tabanında kalır ve sayı yalnız düşer. Her girdinin dosyası ortak kayıt
# kilidini (`RecordWriteLock.run`; hesap denetimi kilit içinde, geri alma verisi yok) çağırmak ZORUNDA, yoksa
# GATE-EXEMPT ihlali. Liste en çok DÖRT girdidir; beşinci girdi yeni bir karar ister.
GATE_EXEMPT_NAMED = (
    ("onarım", "core/health/data_self_check.dart"),
    ("göç", "core/migrations/migration_runner.dart"),
    ("yedekten geri yükleme", "core/sync/resync_backup_restore.dart"),
    ("öz denetim: kimliksiz bozuk satır silme", "core/health/data_self_check.dart"),
)
GATE_EXEMPT_MAX = 4
GATE_EXEMPT_LOCK_RE = re.compile(r"\bRecordWriteLock\s*\.\s*run\b")
# Kayıt yazan/silen HiveService public API'leri (hive_service.dart'tan TÜMÜ; Dayanak §4 + takma adlar).
GATE_HIVE_APIS = (
    "addSupplement", "addDailyLog", "deleteDailyLog", "clearDailyLogsForDate",
    "writeTracker", "writeTrackers", "deleteTracker", "writeCategory", "deleteCategory",
    "writeTrackerEntry", "deleteTrackerEntry", "deleteEntriesByTrackerId", "deleteEntriesByDateAndTracker",
    "writeCategoryEntry", "deleteCategoryEntry", "deleteEntriesByCategoryId",
    "writeTrackerPlan", "deleteTrackerPlan", "deletePlansByTrackerId",
    "writeCategoryPlan", "deleteCategoryPlan", "deletePlansByCategoryId",
    "deleteTrackerByStorageKey", "deleteEntryByStorageKey", "deletePlanByStorageKey",
    "writeJournalEntries", "writeLifestyleActivity", "deleteLifestyleActivity",
    "writeHealthEntry", "writeStreakDayStatus", "removeStreakDayStatus",
    "putTrackerRecordInScope", "deleteTrackerRecordInScope",  # izci ham yazımı (kapı yürütücüsü)
    "writeBox",  # genel kutu yazımı (günlük, kişi kartları): kayıt yazar, kapı arkasına girer
)
# Kapsam DIŞI sınıflar (kural bunları saymaz; gerekçe):
#   ayar/meta: writeAppMeta, writeSchemaVersion, writeUserProfile, saveUserIdentity, writeScopedMeta,
#     writeEntitlement/clearEntitlementForScope (hak durumu = ayar), writeHydrationGoalMl, writeReduceMotion, bayraklar
#   tanı: appendLog, appendSyncLog, appendConflictAudit, clearLogs/clearHealthLogs
#   kimlik bilgisi: writeSecureSetting/deleteSecureSetting, writeProviderCredentialDenied
#   önbellek/türev: writeAiContextSummary, writeWeeklyInsight, writeCurrentUserStatus (seri kullanıcı durumu türevi)
#   eşitleme iç işi: writeTombstone, writeTombstoneRaw (yedekten geri yükleme), deleteTombstone, writePermanentErasures
#   toplu sıfırlama/hesap silme: clearScopeData, clearAllUserData, wipeAllDeviceBoxes, clearLocalCache
GATE_HIVE_RE = re.compile(
    r"\bHiveService\s*(?:\.\s*instance\s*)?(?:\.\.|\.)\s*(?:%s)\b" % "|".join(GATE_HIVE_APIS)
)
# Drift: çağrı satır sınırından bağımsız aranır (dart format çıktısı: çok satırlı, sonda virgül).
_DB = r"_?\w*(?:[dD]b|[dD]atabase)\w*"  # AppDatabase alıcı adları: _db, db, database, appDb ...
_VERBS = r"(?:into|update|updateOwn|delete|insert|insertAll|insertOnConflictUpdate|replace|replaceAll|deleteWhere)"
GATE_DRIFT_RE = re.compile(
    # alıcı.fiil(değişken)  ·  alıcı.customUpdate/customStatement/customInsert/batch(
    r"\b%(db)s\s*\.\s*(?:update|updateOwn|delete)\s*\(\s*(?P<v>\w+)\s*,?\s*\)"
    r"|\b%(db)s\s*\.\s*(?:customUpdate|customStatement|customInsert|batch)\s*\("
    # .fiil(db.tablo) ya da batch içinde .fiil(db.tablo, ...)
    r"|\.\s*%(verbs)s\s*\(\s*%(db)s\s*\.\s*(?P<t>\w+)\s*,?\s*[,)]"
    # .into(değişken)
    r"|\.\s*into\s*\(\s*(?P<i>\w+)\s*,?\s*\)" % {"db": _DB, "verbs": _VERBS}
)
GATE_DRIFT_SELF_CLASS_RE = re.compile(r"\bextends\s+(?:_\$\w+|DatabaseAccessor\b|GeneratedDatabase\b)")
GATE_DRIFT_SELF_RE = re.compile(
    r"(?<![\w.])(?:(?:into|update|delete)\s*\(\s*(?P<s>\w+)\s*,?\s*\)|(?:customUpdate|customStatement|customInsert|batch)\s*\()"
)
# Kayıt olmayan Drift tabloları (ayar): kapı kapsamı dışı. Açık ve küçük tutulur.
GATE_DRIFT_EXEMPT_TABLES = {"todayCardConfigs"}  # Bugün kartı yapılandırması = ayar, kullanıcı kaydı değil
GATE_COUNT_RULES = ("SIZE", "GATE-HIVE", "GATE-DRIFT", "GATE-BOX")
# Dize içeriği ve yorumlar atılır; dize içindeki `//` (URL) sonrasını yorum sanmaz.
GATE_STRIP_RE = re.compile(
    r"'''.*?'''|\"\"\".*?\"\"\"|'(?:\\.|[^'\\\n])*'|\"(?:\\.|[^\"\\\n])*\"|//[^\n]*|/\*.*?\*/", re.S
)


def _gate_strip(m):
    return "" if m.group(0)[:2] in ("//", "/*") else "''"


def gate_allowed(rel):
    return rel in GATE_ALLOWED_FILES or rel.startswith(GATE_ALLOWED_PREFIXES)


def gate_counts(text):
    """(hive_çağrı_sayısı, drift_yazım_sayısı); yorum ve dize içeriği atılır."""
    code = GATE_STRIP_RE.sub(_gate_strip, text)
    hive = len(GATE_HIVE_RE.findall(code))
    drift = 0
    for m in GATE_DRIFT_RE.finditer(code):
        table = m.group("v") or m.group("t") or m.group("i")
        if table not in GATE_DRIFT_EXEMPT_TABLES:
            drift += 1
    # Drift veritabanı/DAO alt sınıfının kendi içinde alıcısız çağrı: `delete(edges).go()`
    if GATE_DRIFT_SELF_CLASS_RE.search(code):
        for m in GATE_DRIFT_SELF_RE.finditer(code):
            if m.group("s") not in GATE_DRIFT_EXEMPT_TABLES:
                drift += 1
    return hive, drift


# L2-048 — kutuya doğrudan yazım. Kutu, ADINA göre değil onu AÇANA göre izlenir: `Box`/`LazyBox`/`BoxBase` ve
# sarmalayıcıları `OwnedBox`/`OwnedView` tipli her bildirim (alan, parametre, getter, işlev dönüşü; sınıf üyeleri
# bütün lib/ için), `Hive`/`EncryptedBoxOpener` açılışları ve bunlardan atanan, döndürülen her ad.
# Sayılan yazım:
#   put/putAll/putAt/deleteAt  HER alıcıda (koleksiyonlarda bu adlar yok; kaynağı izlenemeyen alıcı da sayılır ve
#                              listede gerekçesiyle durur)
#   add/addAll/delete/deleteAll/clear/remove/deleteFromDisk  alıcısı kutu ise (ya da adı `box` ile bitiyorsa)
#   Hive.deleteBoxFromDisk
_BOX_NAMES = r"(?:Box|LazyBox|BoxBase|OwnedBox|OwnedView)\b"
_BOX_TYPE = _BOX_NAMES + r"(?:\s*<(?:[^<>()]|\((?:[^()])*\)|<(?:[^<>]|<[^<>]*>)*>)*>)?\??"
BOX_DECL_RE = re.compile(
    r"(?<![\w.<])(?:%(t)s|Future(?:Or)?<\s*%(t)s\s*>)(?:\s+Function\s*\([^()]*\))?\s+(?:get\s+)?(\w+)" % {"t": _BOX_TYPE})
BOX_ASSIGN_RE = re.compile(r"\b(\w+)\s*(?:\?\?)?=(?![=>])")
BOX_ARROW_RE = re.compile(r"(?:\bget\s+(\w+)|\b(\w+)\s*\([^()]*\))\s*(?:async\s*)?=>")
BOX_BODY_RE = re.compile(r"\b(\w+)\s*\([^()]*\)\s*(?:async\s*)?\{")
BOX_CLASS_RE = re.compile(r"\b(?:class|mixin|enum|extension)\s+(\w+)[^{;]*\{")
BOX_WRITE_RE = re.compile(
    r"(?P<op>\?\.\.|\.\.|\?\.|\.)\s*(?P<w>put|putAll|putAt|deleteAt|add|addAll|delete|deleteAll|clear|remove|"
    r"deleteFromDisk|deleteBoxFromDisk)\b(?=\s*[(,;)\]}])")
BOX_ANY_RECEIVER = {"put", "putAll", "putAt", "deleteAt"}
_KEYWORDS = {"if", "for", "while", "switch", "catch", "return", "await", "else"}


def _matching_open(code, i):
    """code[i] is ')' or ']': index of its opening bracket, or -1."""
    depth = 0
    while i >= 0:
        if code[i] in ")]}":
            depth += 1
        elif code[i] in "([{":
            depth -= 1
            if not depth:
                return i
        i -= 1
    return -1


def _receiver(code, end):
    """The expression that ends before [end]: (parenthesised inside or None, [member names from left to right])."""
    names, i = [], end - 1
    while True:
        while i >= 0 and code[i] in " \t\r\n!?":
            i -= 1
        called = False
        while i >= 0 and code[i] in ")]":
            j = _matching_open(code, i)
            if j < 0:
                return None, names
            inside, called = code[j + 1:i], code[i] == ")"
            i = j - 1
            while i >= 0 and code[i] in " \t\r\n!?":
                i -= 1
            if i >= 0 and code[i] == ">":  # open<Map>(..)
                depth = 0
                while i >= 0:
                    depth += {">": 1, "<": -1}.get(code[i], 0)
                    i -= 1
                    if not depth:
                        break
            if called and (i < 0 or not (code[i].isalnum() or code[i] == "_")):
                return inside, names
        j = i
        while j >= 0 and (code[j].isalnum() or code[j] in "_$"):
            j -= 1
        name = code[j + 1:i + 1]
        if not name or name in _KEYWORDS:
            return (inside if called else None), names
        names.insert(0, name)
        i = j
        while i >= 0 and code[i] in " \t\r\n":
            i -= 1
        if i < 0 or code[i] != ".":
            return None, names
        if i > 0 and code[i - 1] == ".":  # an earlier section of the same cascade
            names.pop(0)
            i -= 2
        else:
            i -= 1


def _box_chain(parts, names, members):
    inside, chain = parts
    if not chain:
        return inside is not None and _box_value(inside, names, members)
    last, owner = chain[-1], chain[-2] if len(chain) > 1 else None
    if owner == "Hive":
        return last in ("box", "lazyBox", "openBox", "openLazyBox")
    if owner == "EncryptedBoxOpener":
        return last == "open"
    if owner and "%s.%s" % (owner, last) in members:
        return True
    if owner in (None, "this"):
        return last in names or re.fullmatch(r"\w*[bB]ox", last) is not None
    return last in members or re.fullmatch(r"\w*[bB]ox", last) is not None


def _box_value(expr, names, members):
    """Can the expression [expr] give a box? Every branch of `?:` and `??` counts."""
    depth, start, parts = 0, 0, []
    for i, c in enumerate(expr):
        if c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        elif not depth and (c == ":" or (c == "?" and expr[i + 1:i + 2] not in (".", ""))):
            parts.append(expr[start:i])
            start = i + 1
    parts.append(expr[start:])
    for part in parts:
        part = part.strip()
        if re.search(r"\bas\s+%s$" % _BOX_TYPE, part) or _box_chain(_receiver(part, len(part)), names, members):
            return True
    return False


def _expression(code, i):
    """From [i] to the end of the statement or argument."""
    depth, j = 0, i
    while j < len(code):
        c = code[j]
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if not depth:
                break
            depth -= 1
        elif c in ";," and not depth:
            break
        j += 1
    return code[i:j]


def _bindings(code):
    """(name, expression) of every `name = x`, `get name => x` and `name(..) => x`."""
    return [(next(g for g in m.groups() if g), _expression(code, m.end()))
            for rx in (BOX_ASSIGN_RE, BOX_ARROW_RE) for m in rx.finditer(code)]


def _bound_names(code, names, members):
    """Names of one file that hold or give a box, until nothing new is found."""
    names = set(names) | set(BOX_DECL_RE.findall(code))
    bindings = _bindings(code)
    for m in BOX_BODY_RE.finditer(code):
        if m.group(1) in _KEYWORDS:
            continue
        depth, j = 1, m.end()
        while j < len(code) and depth:
            depth += {"{": 1, "}": -1}.get(code[j], 0)
            j += 1
        bindings += [(m.group(1), _expression(code, m.end() + r.end()))
                     for r in re.finditer(r"\breturn\b", code[m.end():j])]
    grown = True
    while grown:
        grown = False
        for name, expr in bindings:
            if name not in names and _box_value(expr, names, members):
                names.add(name)
                grown = True
    return names


def _blank(code, start, opening, closing):
    """[code] from [start] to the matching [closing], what lies deeper in [opening] left out."""
    depth, j, top = 1, start, []
    while j < len(code) and depth:
        depth += {opening: 1, closing: -1}.get(code[j], 0)
        top.append(code[j] if depth == 1 else " ")
        j += 1
    return "".join(top)


def box_members(texts):
    """`Class.member` (and, when public, `member`) of the class members of all of lib/ that are declared with a box
    type or are bound to a box: fields, getters and functions, never their parameters or locals."""
    bodies = []
    for text in texts:
        code = GATE_STRIP_RE.sub(_gate_strip, text)
        bodies += [(m.group(1), _blank(code, m.end(), "{", "}")) for m in BOX_CLASS_RE.finditer(code)]
    members = set()

    def add(owner, name):
        members.add("%s.%s" % (owner, name))
        if not name.startswith("_") and name not in ("open", "store"):
            members.add(name)

    for owner, body in bodies:
        outside = re.sub(r"\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)", "()", body)
        for name in BOX_DECL_RE.findall(outside):
            add(owner, name)
    bound = [(owner, name, expr) for owner, body in bodies for name, expr in _bindings(body)]
    while True:
        before = len(members)
        for owner, name, expr in bound:
            names = {x.split(".", 1)[1] for x in members if x.startswith(owner + ".")}
            if _box_value(expr, names, members):
                add(owner, name)
        if len(members) == before:
            return members


def gate_box_count(text, members=frozenset()):
    """Kutuya doğrudan yazım sayısı; yorum ve dize içeriği atılır."""
    code = GATE_STRIP_RE.sub(_gate_strip, text)
    names = _bound_names(code, (), members)
    count = 0
    for m in BOX_WRITE_RE.finditer(code):
        called = code[m.end():].lstrip().startswith("(")
        if called and (m.group("w") in BOX_ANY_RECEIVER or m.group("w") == "deleteBoxFromDisk"):
            count += 1
        elif _box_chain(_receiver(code, m.start()), names, members):
            count += 1
    return count


# L2-048 — kapı dışı yazıcılar listesi (tool/gate_writers.tsv). Tabandaki HER GATE-HIVE/GATE-DRIFT/GATE-BOX satırı listede
# gerekçesi ve satırıyla (L2-nnn, LIFE-…) ya da adlı takibiyle (follow-up) durur; listede tabanı olmayan satır da
# kırar. `records` tablosuna (yeni depo) lib/domain/write_gate/ dışından yazan her dosya RECORDS satırıdır.
# Sayım kurallarının göremediği yazıcı UNCOUNTED satırıdır ve dosyası var olmalıdır. Liste yoksa boş sayılır.
GATE_LIST_FILE = os.path.join("tool", "gate_writers.tsv")
GATE_LIST_COUNTED = ("GATE-HIVE", "GATE-DRIFT", "GATE-BOX")
GATE_LIST_KINDS = GATE_LIST_COUNTED + ("RECORDS", "UNCOUNTED")
GATE_LIST_REF_RE = re.compile(r"\b(?:L2-\d{3}|LIFE-[0-9A-Za-z-]+)\b|\bfollow-up\b")
_SQL_WRITE = r"(?:INSERT(?:\s+OR\s+\w+)?\s+INTO|REPLACE\s+INTO|UPDATE(?:\s+OR\s+\w+)?|DELETE\s+FROM)"
_SQL_GAP = r"(?:\s|['\"]\s*['\"])+"  # boşluk ya da bitişik dizgelerin ekleri: 'INSERT INTO ' 'records'
RECORDS_WRITE_RE = re.compile(
    # SQL: anahtar sözcükler TÜMÜ büyük ya da TÜMÜ küçük harf ("Update records" gibi arayüz metni sayılmaz)
    r"\b(?:%(up)s|%(low)s)%(gap)s[\"`]?records[\"`]?(?!\w)"
    # Drift: alıcılı ya da alıcısız (DAO/veritabanı sınıfı içinde) fiil(records) / fiil(db.records)
    r"|(?<![\w])(?:into|update|updateOwn|delete|deleteWhere|insert\w*|replace\w*)\s*\(\s*(?:\w+\s*\.\s*)?records\s*,?\s*[,)]"
    # Drift tablo uzantısı ve yöneticiler: db.records.insertOne(..), db.managers.records.create(..)
    r"|\brecords\s*\.\s*(?:insert\w*|update|delete\w*|replace\w*)\s*\("
    r"|\bmanagers\s*\.\s*records\b" % {"up": _SQL_WRITE, "low": _SQL_WRITE.lower().replace(r"\s", r"\s").replace(r"\w", r"\w"),
                                         "gap": _SQL_GAP}
)
# Tablo adı değişkenle verilen SQL yazımı ('DELETE FROM "$table"') ve dosyada `'records'` tablo adı: yazıcı sayılır.
RECORDS_NAME_RE = re.compile(r"['\"]records['\"]")
DYNAMIC_SQL_WRITE_RE = re.compile(r"\b%s\s+[\"`]?\$" % _SQL_WRITE)


def read_gate_list(root):
    """{(tür, dosya): gerekçe} ve biçim sorunları."""
    out, problems = {}, []
    path = os.path.join(root, GATE_LIST_FILE)
    if not os.path.exists(path):
        return out, problems
    with open(path, encoding="utf-8") as fh:
        for n, raw in enumerate(fh, 1):
            raw = raw.rstrip("\n")
            if not raw.strip() or raw.startswith("#"):
                continue
            parts = raw.split("\t")
            if len(parts) != 3 or parts[0] not in GATE_LIST_KINDS or not parts[1].strip():
                problems.append("GATE-LIST\t%s:%d\tsatır okunamadı" % (GATE_LIST_FILE, n))
                continue
            kind, src, why = parts
            if (kind, src) in out:
                problems.append("GATE-LIST\t%s\t%s iki kez" % (src, kind))
            elif not GATE_LIST_REF_RE.search(why):
                problems.append("GATE-LIST\t%s\t%s gerekçesi satır ya da takip adı taşımıyor" % (src, kind))
            out[(kind, src)] = why
    return out, problems


def records_writers(root):
    """lib/ içinde `records` tablosuna yazan dosyalar (dize içi SQL dahil, yorumlar hariç), kapının kendisi hariç."""
    lib_dir = os.path.join(root, "lib")
    out = set()
    for dirpath, _dirs, names in os.walk(lib_dir):
        for name in names:
            rel = os.path.relpath(os.path.join(dirpath, name), lib_dir).replace(os.sep, "/")
            if not name.endswith(".dart") or is_generated(rel) or rel.startswith("domain/write_gate/"):
                continue
            with open(os.path.join(lib_dir, rel), encoding="utf-8", errors="replace") as fh:
                text = COMMENT_RE.sub("", fh.read())
            if RECORDS_WRITE_RE.search(text) or (RECORDS_NAME_RE.search(text) and DYNAMIC_SQL_WRITE_RE.search(text)):
                out.add(rel)
    return out


def gate_list_problems(root, baseline):
    """L2-048: kapı dışı yazıcılar listesinin tabanla, `records` yazıcılarıyla ve dosyalarla uyuşmazlıkları."""
    listed, problems = read_gate_list(root)
    gate_rows = set()
    for ln in baseline or ():
        parts = ln.split("\t")
        if parts[0] in GATE_LIST_COUNTED:
            gate_rows.add((parts[0], parts[1]))
    for kind, src in sorted(gate_rows):
        if (kind, src) not in listed:
            problems.append("GATE-LIST\t%s\t%s tabanda, listede izni yok" % (src, kind))
    writers = records_writers(root)
    for src in sorted(writers):
        if ("RECORDS", src) not in listed:
            problems.append("GATE-LIST\t%s\tRECORDS kapı dışında records yazıyor, listede izni yok" % src)
    for kind, src in sorted(listed):
        if kind in GATE_LIST_COUNTED and (kind, src) not in gate_rows:
            problems.append("GATE-LIST\t%s\t%s listede, tabanda yok (listeden silin)" % (src, kind))
        elif kind == "RECORDS" and src not in writers:
            problems.append("GATE-LIST\t%s\tRECORDS listede, records yazmıyor (listeden silin)" % src)
        elif kind == "UNCOUNTED" and not os.path.exists(os.path.join(root, "lib", src)):
            problems.append("GATE-LIST\t%s\tUNCOUNTED dosya yok (listeden silin)" % src)
    return problems


# LIFE-177: boş catch yasağı YALNIZ yeni lib/core/error/ dosyalarında. Var olan 69 boş catch tabana yazılmaz;
# kapsam dilim 5'te bütün lib/'e açılır. Var olan core/error dosyaları kapsam dışıdır (içlerinde boş catch yok,
# ama "yeni dosya" tanımı: bu listede olmayan her core/error dosyası kapsamdadır).
EMPTY_CATCH_SCOPE = ("core/error/",)
EMPTY_CATCH_LEGACY = {"core/error/error_handler.dart", "core/error/global_error_notifier.dart"}
COMMENT_RE = re.compile(r"//[^\n]*|/\*.*?\*/", re.S)
EMPTY_CATCH_RE = re.compile(r"\bcatch\s*\([^)]*\)\s*\{\s*\}")


def has_empty_catch(text):
    """Yorum satırları atılır: yalnız yorum içeren catch gövdesi de boş sayılır."""
    return bool(EMPTY_CATCH_RE.search(COMMENT_RE.sub("", text)))


def is_generated(rel):
    return rel.endswith(GENERATED_SUFFIXES) or rel.startswith(GENERATED_PREFIXES)


def scan(lib_dir):
    """lib/ altındaki .dart dosyaları: {göreli_yol: (satır_sayısı, [(tür, hedef)])}"""
    files = {}
    for dirpath, _dirs, names in os.walk(lib_dir):
        for name in names:
            if not name.endswith(".dart"):
                continue
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, lib_dir).replace(os.sep, "/")
            with open(full, encoding="utf-8", errors="replace") as fh:
                text = fh.read()
            edges = []
            for _q, target in DIRECTIVE_RE.findall(text):
                if target.startswith("dart:"):
                    continue
                if target.startswith("package:lifeos/"):
                    edges.append(("lib", target[len("package:lifeos/"):]))
                elif target.startswith("package:"):
                    edges.append(("pkg", target[len("package:"):].split("/", 1)[0]))
                else:
                    resolved = posixpath.normpath(posixpath.join(posixpath.dirname(rel), target))
                    if not resolved.startswith(".."):
                        edges.append(("lib", resolved))
            files[rel] = (text.count("\n") + (0 if text.endswith("\n") or not text else 1), edges)
    return files


def find_cycles(files):
    """Özellik düzeyi içe aktarma grafiğinde (features/<a> -> features/<b>) 1'den büyük SCC'ler (Tarjan)."""
    graph = {}
    for src, (_n, edges) in files.items():
        a = feature_of(src)
        if not a:
            continue
        graph.setdefault(a, set())
        for kind, tgt in edges:
            if kind == "lib":
                b = feature_of(tgt)
                if b and b != a:
                    graph[a].add(b)
                    graph.setdefault(b, set())
    index, low, on_stack, stack, sccs, counter = {}, {}, set(), [], [], [0]
    sys.setrecursionlimit(10000)

    def visit(v):
        index[v] = low[v] = counter[0]
        counter[0] += 1
        stack.append(v)
        on_stack.add(v)
        for w in sorted(graph[v]):
            if w not in index:
                visit(w)
                low[v] = min(low[v], low[w])
            elif w in on_stack:
                low[v] = min(low[v], index[w])
        if low[v] == index[v]:
            comp = []
            while True:
                w = stack.pop()
                on_stack.discard(w)
                comp.append(w)
                if w == v:
                    break
            if len(comp) > 1:
                sccs.append(sorted(comp))

    for v in sorted(graph):
        if v not in index:
            visit(v)
    return sorted(sccs)


def collect(root):
    lib_dir = os.path.join(root, "lib")
    files = scan(lib_dir)
    found = set()  # (kural, kaynak, hedef_etiketi)
    for src, (_n, edges) in files.items():
        if is_generated(src):
            continue
        for kind, tgt in edges:
            for rule_id, _desc, cond in RULES:
                if cond(src, kind, tgt):
                    found.add((rule_id, src, tgt if kind == "lib" else "pkg:" + tgt))
    for src in files:
        if is_generated(src) or src in EMPTY_CATCH_LEGACY or not src.startswith(EMPTY_CATCH_SCOPE):
            continue
        with open(os.path.join(lib_dir, src), encoding="utf-8", errors="replace") as fh:
            if has_empty_catch(fh.read()):
                found.add(("EMPTY-CATCH", src, "catch"))
    texts = {}
    for src in files:
        if not is_generated(src):
            with open(os.path.join(lib_dir, src), encoding="utf-8", errors="replace") as fh:
                texts[src] = fh.read()
    members = box_members(texts.values())
    for src in files:
        if is_generated(src) or gate_allowed(src):
            continue
        with open(os.path.join(lib_dir, src), encoding="utf-8", errors="replace") as fh:
            text = fh.read()
        hive, drift = gate_counts(text)
        box = gate_box_count(text, members)
        if hive:
            found.add(("GATE-HIVE", src, str(hive)))
        if drift:
            found.add(("GATE-DRIFT", src, str(drift)))
        if box:
            found.add(("GATE-BOX", src, str(box)))
    if len(GATE_EXEMPT_NAMED) > GATE_EXEMPT_MAX:
        found.add(("GATE-EXEMPT", "-", "liste %d > %d" % (len(GATE_EXEMPT_NAMED), GATE_EXEMPT_MAX)))
    for _name, src in GATE_EXEMPT_NAMED:
        path = os.path.join(lib_dir, src)
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8", errors="replace") as fh:
            code = GATE_STRIP_RE.sub(_gate_strip, fh.read())
        if not GATE_EXEMPT_LOCK_RE.search(code):
            found.add(("GATE-EXEMPT", src, "kilitsiz"))
    sizes = {src: n for src, (n, _e) in files.items() if not is_generated(src) and n > SIZE_CEILING}
    cycles = find_cycles(files)
    return found, sizes, cycles, len(files)


def to_lines(found, sizes, cycles):
    lines = {"\t".join(item) for item in found}
    lines |= {"SIZE\t%s\t%d" % (f, n) for f, n in sizes.items()}
    lines |= {"CYCLE\t%s\t-" % "+".join(c) for c in cycles}
    return lines


def read_baseline(path):
    if not os.path.exists(path):
        return None
    out = set()
    with open(path, encoding="utf-8") as fh:
        for raw in fh:
            raw = raw.rstrip("\n")
            if raw and not raw.startswith("#"):
                out.add(raw)
    return out


def write_baseline(path, lines):
    header = [
        "# LIFE-149 mimari kapı tabanı: MEVCUT ihlaller. Yeni ihlal kapıyı kırar; taban yalnız küçülür.",
        "# Biçim: KURAL<TAB>kaynak (lib'e göre)<TAB>hedef  ·  SIZE<TAB>dosya<TAB>satır  ·  CYCLE<TAB>üyeler+…<TAB>-",
        "# Yeniden üretmek için: python3 tool/architecture_rules.py --update-baseline  (PR farkında gözden geçirilir)",
    ]
    with open(path, "w", encoding="utf-8") as fh:
        fh.write("\n".join(header + sorted(lines)) + "\n")


def split_sizes(lines):
    """Sayı kuralları (SIZE, GATE-*) -> {(kural, dosya): sayı}; kalanlar küme."""
    sizes, rest = {}, set()
    for ln in lines:
        parts = ln.split("\t")
        if parts[0] in GATE_COUNT_RULES:
            sizes[(parts[0], parts[1])] = int(parts[2])
        else:
            rest.add(ln)
    return sizes, rest


def evaluate_gate(cur, base):
    """LIFE-099 M1 sayı karşılaştırması: aşım/yeni dosya kırar, düşüş 'giderildi'."""
    new, fixed = [], []
    for (rule, f), n in sorted(cur.items()):
        if rule == "SIZE":
            continue
        if (rule, f) not in base:
            new.append("%s\t%s\t%d (tabanda yok)" % (rule, f, n))
        elif n > base[(rule, f)]:
            new.append("%s\t%s\t%d (tabanda %d; arttı)" % (rule, f, n, base[(rule, f)]))
        elif n < base[(rule, f)]:
            fixed.append("%s\t%s\t%d (tabanda %d; azaldı, baseline küçült)" % (rule, f, n, base[(rule, f)]))
    for (rule, f), n in sorted(base.items()):
        if rule != "SIZE" and (rule, f) not in cur:
            fixed.append("%s\t%s\t(giderildi; tabanda %d, baseline küçült)" % (rule, f, n))
    return new, fixed


def evaluate(current, baseline):
    """Yeni ihlaller (kapıyı kıran) ve giderilenler (tabandan silinebilir)."""
    cur_all, cur_rest = split_sizes(current)
    base_all, base_rest = split_sizes(baseline)
    g_new, g_fixed = evaluate_gate(cur_all, base_all)
    cur_sizes = {f: n for (r, f), n in cur_all.items() if r == "SIZE"}
    base_sizes = {f: n for (r, f), n in base_all.items() if r == "SIZE"}
    new, fixed, stale = [], [], []
    # döngü: üyeleri tabandaki bir döngünün alt kümesi değilse YENİ
    base_cycles = [set(x.split("\t")[1].split("+")) for x in base_rest if x.startswith("CYCLE\t")]
    for ln in sorted(cur_rest):
        if ln.startswith("CYCLE\t"):
            members = set(ln.split("\t")[1].split("+"))
            if not any(members <= b for b in base_cycles):
                new.append(ln)
        elif ln not in base_rest:
            new.append(ln)
    for ln in sorted(base_rest - cur_rest):
        if not ln.startswith("CYCLE\t"):
            stale.append(ln)
    for f, n in sorted(cur_sizes.items()):
        if f not in base_sizes:
            new.append("SIZE\t%s\t%d (tavan %d, tabanda yok)" % (f, n, SIZE_CEILING))
        elif n > base_sizes[f]:
            new.append("SIZE\t%s\t%d (tabanda %d; büyüdü)" % (f, n, base_sizes[f]))
        elif n < base_sizes[f]:
            fixed.append("SIZE\t%s\t%d (tabanda %d; küçüldü)" % (f, n, base_sizes[f]))
    for f, n in sorted(base_sizes.items()):
        if f not in cur_sizes:
            fixed.append("SIZE\t%s\t(tavanın altında ya da silindi; tabanda %d)" % (f, n))
    return new + g_new, fixed + g_fixed, stale


def counts(lines):
    out = {r: 0 for r in RULE_IDS}
    for ln in lines:
        out[ln.split("\t")[0]] = out.get(ln.split("\t")[0], 0) + 1
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description="LIFE-149 mimari kapı kapsamı")
    mode = ap.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="yeni ihlal varsa çıkış 1 (varsayılan)")
    mode.add_argument("--report", action="store_true", help="yalnız rapor, hiç başarısız olmaz")
    mode.add_argument("--update-baseline", action="store_true", help="tabanı mevcut durumla yeniden yaz")
    ap.add_argument("--root", default=os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
    ap.add_argument("--baseline", default=None)
    args = ap.parse_args(argv)
    baseline_path = args.baseline or os.path.join(args.root, "tool", "architecture_baseline.tsv")

    found, sizes, cycles, nfiles = collect(args.root)
    current = to_lines(found, sizes, cycles)

    if args.update_baseline:
        write_baseline(baseline_path, current)
        print("taban yazıldı: %s (%d satır)" % (baseline_path, len(current)))
        return 0

    baseline = read_baseline(baseline_path)
    print("🔍 Architecture rules (LIFE-149): %d dosya taraması, tavan %d satır" % (nfiles, SIZE_CEILING))
    cur_counts = counts(current)
    base_counts = counts(baseline or set())
    print("%-12s %7s %7s" % ("kural", "şimdi", "taban"))
    for rid in RULE_IDS:
        print("%-12s %7d %7d" % (rid, cur_counts.get(rid, 0), base_counts.get(rid, 0)))
    for c in cycles:
        print("  döngü (rapor): %s" % " ↔ ".join(c))

    if args.report:
        return 0
    if baseline is None:
        print("❌ Taban dosyası yok: %s (python3 tool/architecture_rules.py --update-baseline)" % baseline_path)
        return 1
    new, fixed, stale = evaluate(current, baseline)
    listed = gate_list_problems(args.root, baseline)
    for ln in listed:
        print("❌ GATE-LIST (kapı dışı yazıcı listesi, tool/gate_writers.tsv): %s" % ln.split("\t", 1)[1].replace("\t", "  "))
    for ln in fixed:
        print("↓ giderildi (tabandan silinebilir): %s" % ln.replace("\t", "  "))
    for ln in stale:
        print("❌ BASELINE-STALE (artık gerekmeyen katman istisnası; satırı tabandan silin): %s" % ln.replace("\t", "  "))
    if new:
        for ln in new:
            print("❌ YENİ mimari ihlal: %s" % ln.replace("\t", "  "))
    if new or stale or listed:
        print("")
        print("🚫 ARCHITECTURE RULES VIOLATION. Yeni ihlal ekleme; mevcut olanlar tabanda (tool/architecture_baseline.tsv);"
              " giderilen katman istisnası tabandan aynı değişiklikte silinir.")
        return 1
    print("✅ Architecture rules clean (yeni ihlal yok).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
