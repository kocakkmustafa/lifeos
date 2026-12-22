#!/usr/bin/env python3
"""LIFE-090a dilim 1 — otomatik politika denetimi: Y4 (reklam/analitik SDK), Y5 ("cihazda AI" iddiası),
Y11 (kaynak başlığı lisans izi) ve banka dili. L2-197: uçtan uca şifreleme iddiası (Y5), cihaz izni ve
toplanan veri kaydı (Y4/Y5), Y1–Y12 kural -> koruyan test haritası.

Koşu: python3 -I tool/policy_check.py [--root <depo>] [--out <klasör>] [--rules <klasör>]
Yalnız standart kütüphane, ağ yok. Çıkış 1 yalnız kesin ihlalde ("violation");
"review" sınıfı bulgu yazılır ama kırmaz. Kurallar: tool/policy/*.json.
"""
import argparse
import fnmatch
import hashlib
import json
import os
import plistlib
import re
import sys
import xml.etree.ElementTree as ET

RULE_VERSION = "1"
HERE = os.path.dirname(os.path.abspath(__file__))
SKIP_DIRS = {".git", ".dart_tool", "build", "target", "node_modules", "Pods", ".gradle", "__pycache__"}


def load(rules_dir, name):
    with open(os.path.join(rules_dir, name), encoding="utf-8") as fh:
        return json.load(fh)


def decode(raw):
    if raw[:2] in (b"\xff\xfe", b"\xfe\xff"):
        return raw.decode("utf-16", errors="replace")
    return raw.decode("utf-8-sig", errors="replace")


def read_text(path):
    try:
        with open(path, "rb") as fh:
            return decode(fh.read())
    except OSError:
        return None


def sha256(path):
    if not os.path.isfile(path):
        return None
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        h.update(fh.read())
    return h.hexdigest()


def walk(root, sub):
    """root/sub altındaki tüm dosyalar (göreli yol, '/' ayraçlı); atlanan dizinler hariç."""
    base = os.path.join(root, sub)
    for dp, dns, fns in os.walk(base):
        dns[:] = sorted(d for d in dns if d not in SKIP_DIRS)
        for fn in sorted(fns):
            yield os.path.relpath(os.path.join(dp, fn), root).replace(os.sep, "/")


def glob_files(root, pattern):
    """'a/**/*.md', 'README.md' ya da 'dir/*.x' kalıbına uyan göreli yollar."""
    if "*" not in pattern:
        return [pattern] if os.path.isfile(os.path.join(root, pattern)) else []
    top = pattern.split("*", 1)[0].rsplit("/", 1)[0] if "/" in pattern.split("*", 1)[0] else ""
    rx = re.compile("^" + re.escape(pattern).replace(r"\*\*/", "(?:.*/)?").replace(r"\*", "[^/]*") + "$")
    return [p for p in walk(root, top) if rx.match(p)]


def finding(rule, severity, file, line, detail, key=None, match=None):
    f = {"rule": rule, "severity": severity, "file": file, "line": line, "detail": detail}
    if key is not None:
        f["key"] = key
    if match is not None:
        f["match"] = match
    return f


def apply_known(findings, known):
    """Bilinen-ihlal tabanı: eşleşen ihlal "known" olur (kırmaz); taban dışı ihlal kalır;
    tabanda olup eşleşmeyen (ya da sayısı azalan) kayıt BASELINE-STALE ihlalidir.
    Eşleşme satıra değil anahtara (ARB) ya da eşleşen metne bağlıdır; kayıt `count` (varsayılan 1) taşır."""
    out, used = [], {}
    entries = []
    for e in known.get("entries", []):  # file/key liste olabilir: dosya x anahtar kombinasyonlarına açılır
        for fl in (e["file"] if isinstance(e["file"], list) else [e["file"]]):
            for ky in (e["key"] if isinstance(e.get("key"), list) else [e.get("key")]):
                x = {k: v for k, v in e.items() if k != "key"}
                x["file"] = fl
                if ky is not None:
                    x["key"] = ky
                entries.append(x)
    for f in findings:
        hit = None
        if f["severity"] == "violation":
            for i, e in enumerate(entries):
                same = e["rule"] == f["rule"] and e["file"] == f["file"]
                if same and (("key" in e and e["key"] == f.get("key")) or ("key" not in e and e.get("match") == f.get("match"))):
                    if used.get(i, 0) < e.get("count", 1):
                        hit = i
                        break
        if hit is None:
            out.append(f)
        else:
            used[hit] = used.get(hit, 0) + 1
            g = dict(f)
            g["severity"] = "known"
            g["ticket"] = entries[hit].get("ticket")
            out.append(g)
    for i, e in enumerate(entries):
        if used.get(i, 0) < e.get("count", 1):
            out.append(finding("BASELINE-STALE", "violation", "tool/policy/known_violations.json", 0,
                               "baseline entry no longer matches (%s %s %s, matched %d of %d)" % (
                                   e["rule"], e["file"], e.get("key") or e.get("match"), used.get(i, 0), e.get("count", 1))))
    return out


def line_of(text, pos):
    return text.count("\n", 0, pos) + 1


def flatten(text):
    """Tek satır sonlarını boşluğa çevirir (ofsetler korunur); boş satır paragraf sınırı kalır."""
    return re.sub(r"(?<!\n)\n(?!\n)", " ", text)


# ── Y4 ─────────────────────────────────────────────────────────────────────
def lock_names(text):
    names, in_pk = [], False
    for ln in text.splitlines():
        if ln.startswith("packages:"):
            in_pk = True
            continue
        if in_pk and re.match(r"^\S", ln):
            in_pk = False
        m = re.match(r"^  ([A-Za-z0-9_.\-]+):\s*$", ln) if in_pk else None
        if m:
            names.append(m.group(1))
    return names


def native_deps(root, files):
    """(ad, dosya, satır) üçlüleri: Podfile.lock/Podfile pod adları ve Gradle koordinatları."""
    out = []
    for rel in files:
        text = read_text(os.path.join(root, rel)) or ""
        for i, ln in enumerate(text.splitlines(), 1):
            if rel.endswith("Podfile.lock"):
                m = re.match(r"^\s+- \"?([^\s\"(]+)", ln)
                if m and not ln.startswith("DEPENDENCIES"):
                    out.append((m.group(1), rel, i))
            elif rel.endswith("Podfile"):
                m = re.match(r"^\s*pod\s+['\"]([^'\"]+)['\"]", ln)
                if m:
                    out.append((m.group(1), rel, i))
            elif rel.endswith(".toml"):  # Gradle sürüm kataloğu: yorum dışı satır adı olarak taranır
                code = ln.split("#", 1)[0].strip()
                if code:
                    out.append((code, rel, i))
            elif "gradle" in os.path.basename(rel):
                if re.search(r"\b(implementation|api|classpath|compileOnly|runtimeOnly|kapt|ksp)\b", ln):
                    for m in re.finditer(r"[\"']([\w.\-]+:[\w.\-]+)(?::[^\"']*)?[\"']", ln):
                        out.append((m.group(1), rel, i))
    return out


def check_y4(root, rules, state):
    deny, allow, base = rules["deny"], rules["allow"], rules["baseline"]
    found = []
    deny_pub = {e for e in deny["pub_names"]}
    allowed = {e["name"]: e["why"] for e in allow["allowed"]}
    baseline = set(base["packages"])
    lock_rel = "pubspec.lock"
    names = []
    rust_rel = "rust/pubspec.lock"  # köprü paketinin kendi kilidi; adları aynı listelerden geçer
    rust = read_text(os.path.join(root, rust_rel))
    if rust is None and os.path.isfile(os.path.join(root, "rust/pubspec.yaml")):
        found.append(finding("SCAN-MISSING", "violation", rust_rel, 0, "rust/pubspec.yaml has no lock file; its packages were not checked"))
    for n in lock_names(rust or ""):
        if n in deny_pub:
            found.append(finding("Y4-DENY", "violation", rust_rel, 0, "ad/analytics package: %s" % n))
        elif n not in allowed and n not in baseline:
            found.append(finding("Y4-NEW", "violation", rust_rel, 0, "package outside baseline and allow list, needs a reviewed entry: %s" % n))
    text = read_text(os.path.join(root, lock_rel))
    if text is not None:
        names = lock_names(text)
        state["inputs"][lock_rel] = {"sha256": sha256(os.path.join(root, lock_rel)), "packages": len(names)}
        state["lock_names"] = names
    else:
        state["inputs"][lock_rel] = None
    for n in names:
        ln = next((i for i, l in enumerate(text.splitlines(), 1) if l == "  %s:" % n), 0)
        if n in deny_pub:
            found.append(finding("Y4-DENY", "violation", lock_rel, ln, "ad/analytics package: %s" % n))
        elif n in allowed:
            state["allowed_seen"].append({"name": n, "why": allowed[n]})
        elif n not in baseline:
            found.append(finding("Y4-NEW", "violation", lock_rel, ln, "package outside baseline and allow list, needs a reviewed entry: %s" % n))
    nfiles = []
    for sub in ("ios", "android", "gradle"):
        nfiles += [p for p in walk(root, sub) if re.search(r"(^|/)(Podfile(\.lock)?|[^/]*\.gradle(\.kts)?|libs\.versions\.toml)$", p)]
    for p in ("ios/Podfile.lock", "ios/Podfile"):
        state["inputs"][p] = {"sha256": sha256(os.path.join(root, p))} if os.path.isfile(os.path.join(root, p)) else None
    state["native_files"] = len(nfiles)
    rxs = [re.compile(r, re.I) for r in deny["native_regex"]]
    state["native_deps"] = native_deps(root, nfiles)
    for name, rel, ln in state["native_deps"]:
        if any(r.search(name) for r in rxs):
            found.append(finding("Y4-DENY", "violation", rel, ln, "ad/analytics native dependency: %s" % name))
    for tk in deny["trace_keys"]:
        for rel in glob_files(root, tk["glob"]):
            if not tk["regex"]:
                found.append(finding("Y4-TRACE", "violation", rel, 0, tk["why"]))
                continue
            t = read_text(os.path.join(root, rel)) or ""
            for i, ln_text in enumerate(t.splitlines(), 1):
                if re.search(tk["regex"], ln_text) and not (tk.get("unless_regex") and re.search(tk["unless_regex"], ln_text)):
                    found.append(finding("Y4-TRACE", "violation", rel, i, "%s (%s)" % (tk["why"], tk["regex"])))
    return found


# ── Y5 ─────────────────────────────────────────────────────────────────────
def on_device_fact(root, rules, state):
    c = rules["claims"]
    rx = re.compile(c["fact"]["runner_regex"], re.I)
    why = []
    for n in state.get("lock_names", []):
        if rx.search(n):
            why.append("pubspec.lock:%s" % n)
    for name, rel, _ in state.get("native_deps", []):
        if rx.search(name.split(":")[-1]):
            why.append("%s:%s" % (rel, name))
    exts = tuple(c["fact"]["model_asset_extensions"])
    for rel in walk(root, c["fact"]["model_asset_root"]):
        if rel.lower().endswith(exts):
            why.append(rel)
    return bool(why), why


def claim_hits(text, claims_rules, allowed_rx, claims_rx, ai_rx):
    """[(satır, parça)]; izinli ifadeler boşlukla örtülür, çok satırlı paragraflar birleştirilir."""
    flat = flatten(text)
    for r in allowed_rx:
        flat = r.sub(lambda m: " " * len(m.group(0)), flat)
    hits, spans = [], []
    win = claims_rules["context_window"]
    for cid, rx, needs_ai, cwin in claims_rx:
        w = cwin or win
        for m in rx.finditer(flat):
            if needs_ai and not ai_rx.search(flat[max(0, m.start() - w):m.end() + w]):
                continue
            if any(m.start() < e and s < m.end() for s, e in spans):
                continue  # aynı metni başka kalıp zaten yakaladı: tek bulgu
            spans.append((m.start(), m.end()))
            hits.append((line_of(text, m.start()), cid, re.sub(r"\s+", " ", m.group(0))[:80]))
    return hits


def arb_values(text):
    try:
        data = json.loads(text)
    except ValueError:
        return {}
    return {k: v for k, v in data.items() if not k.startswith("@") and isinstance(v, str)}


def arb_key_line(text, key):
    m = re.search(r'^\s*"%s"\s*:' % re.escape(key), text, re.M)
    return line_of(text, m.start()) if m else 0


def compile_claims(rules):
    c = rules["claims"]
    allowed_rx = [re.compile(p if isinstance(p, str) else p["regex"], re.I) for p in c["allowed_phrases"]]
    claims_rx = [(x["id"], re.compile(x["regex"], re.I), x.get("needs_ai_context", False), x.get("context_window")) for x in c["claims"]]
    return c, allowed_rx, claims_rx, re.compile(c["ai_context_regex"], re.I)


def check_y5(root, rules, state):
    present, why = on_device_fact(root, rules, state)
    state["facts"]["onDeviceAiPresent"] = present
    state["facts"]["onDeviceAiEvidence"] = why
    if present:
        return []
    c, allowed_rx, claims_rx, ai_rx = compile_claims(rules)
    found = []
    for pat in c["scan_files"]:
        for rel in glob_files(root, pat):
            text = read_text(os.path.join(root, rel))
            state["scanned"].add(rel)
            for ln, cid, snip in claim_hits(text or "", c, allowed_rx, claims_rx, ai_rx):
                found.append(finding("Y5-CLAIM", "violation", rel, ln, "%s: \"%s\" but no on-device AI runner/model exists" % (cid, snip), match=snip))
    hit_keys = {}
    other_rx = re.compile(c["other_languages_regex"]) if c.get("other_languages_regex") else None
    for rel in c["arb_sources"]:
        text = read_text(os.path.join(root, rel))
        if text is None:
            continue
        state["scanned"].add(rel)
        for key, val in arb_values(text).items():
            hits = claim_hits(val, c, allowed_rx, claims_rx, ai_rx)
            if hits:  # anahtar başına tek bulgu (taban anahtara bağlı)
                _ln, cid, snip = hits[0]
                more = "" if len(hits) == 1 else " (+%d more: %s)" % (len(hits) - 1, ", ".join(h[1] for h in hits[1:]))
                found.append(finding("Y5-CLAIM", "violation", rel, arb_key_line(text, key), "%s [%s]: \"%s\" but no on-device AI runner/model exists%s" % (cid, key, snip, more), key=key, match=snip))
                hit_keys.setdefault(key, cid)
    if PROPAGATE:
        for rel in glob_files(root, c["arb_glob_all_languages"]):
            if rel in c["arb_sources"]:
                continue
            text = read_text(os.path.join(root, rel)) or ""
            state["scanned"].add(rel)
            vals = arb_values(text)
            if other_rx and not rel.endswith(("app_en.arb", "app_tr.arb")):
                for key, val in vals.items():
                    m = other_rx.search(val)
                    if m and key not in hit_keys:
                        found.append(finding("Y5-CLAIM", "violation", rel, arb_key_line(text, key), "other-on-device-ai [%s]: \"%s\" but no on-device AI runner/model exists" % (key, m.group(0)), key=key, match=m.group(0)))
            for key, cid in hit_keys.items():
                if key in vals:
                    found.append(finding("Y5-PROPAGATED", "violation", rel, arb_key_line(text, key), "key %s flagged in en/tr (%s); translation carries the same claim" % (key, cid), key=key))
    return found


PROPAGATE = True


# ── Y11 ────────────────────────────────────────────────────────────────────
def check_y11(root, rules, state):
    lic = rules["license"]
    rx = re.compile(lic["spdx_deny_regex"])
    exts = tuple(lic["source_extensions"])
    found = []
    for sub in lic["source_roots"]:
        for rel in walk(root, sub):
            if not rel.lower().endswith(exts):
                continue
            state["scanned"].add(rel)
            try:
                with open(os.path.join(root, rel), encoding="utf-8", errors="replace") as fh:
                    head = [next(fh, "") for _ in range(lic["header_lines"])]
            except OSError:
                continue
            for i, ln in enumerate(head, 1):
                m = re.search(r"SPDX-License-Identifier:\s*(.*)", ln)
                if m and rx.search(m.group(1)):
                    found.append(finding("Y11-SPDX", "violation", rel, i, "copyleft/source-available licence header: %s" % m.group(1).strip()[:60]))
    return found


# ── Banka dili ─────────────────────────────────────────────────────────────
def check_bank(root, rules, state):
    b = rules["bank"]
    pats = [(p["id"], re.compile(p["regex"], re.I)) for p in b["patterns"]]
    allowed = [re.compile(a["regex"], re.I) for a in b.get("allowed_phrases", [])]

    def blank(s):
        for r in allowed:
            s = r.sub(lambda m: " " * len(m.group(0)), s)
        return s

    found = []
    for pat in b["scope"]:
        for rel in glob_files(root, pat):
            text = read_text(os.path.join(root, rel)) or ""
            state["scanned"].add(rel)
            if rel.endswith(".arb"):
                for key, val in arb_values(text).items():
                    val = blank(val)
                    for pid, rx in pats:
                        if rx.search(val):
                            found.append(finding("BANK-LANG", "violation", rel, arb_key_line(text, key), "%s [%s]" % (pid, key)))
                continue
            flat = blank(flatten(text))
            for pid, rx in pats:
                for m in rx.finditer(flat):
                    found.append(finding("BANK-LANG", "violation", rel, line_of(text, m.start()), "%s: \"%s\"" % (pid, re.sub(r"\s+", " ", m.group(0))[:60])))
    return found


# ── Y5: uçtan uca şifreleme iddiası ─────────────────────────────────────────
def check_encryption_claims(root, rules, state):
    c = rules["encryption"]
    on = bool(re.search(c["fact"]["on_regex"], read_text(os.path.join(root, c["fact"]["file"])) or ""))
    state["facts"]["encryptedSyncDefaultOn"] = on
    if on:
        return []
    rx = re.compile(c["regex"], re.I)
    allowed = [re.compile(p, re.I) for p in c["allowed_phrases"]]
    found = []
    for pat in c["scan_files"]:
        for rel in glob_files(root, pat):
            if rel in c["exclude"]:
                continue
            state["scanned"].add(rel)
            text = read_text(os.path.join(root, rel)) or ""
            parts = list(arb_values(text).items()) if rel.endswith(".arb") else [(None, text)]
            for key, val in parts:
                flat = flatten(val)
                for r in allowed:
                    flat = r.sub(lambda m: " " * len(m.group(0)), flat)
                for m in rx.finditer(flat):
                    found.append(finding("Y5-ENCRYPT", "violation", rel, arb_key_line(text, key) if key else line_of(val, m.start()),
                                         "end-to-end encryption claim%s: \"%s\" but encrypted sync is off by default" % (" [%s]" % key if key else "", m.group(0)),
                                         key=key, match=m.group(0)))
    return found


# ── Y4/Y5: cihaz izni ve toplanan veri kaydı ───────────────────────────────
ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
TOOLS_NS = "{http://schemas.android.com/tools}"


def read_plist(root, rel):
    try:
        with open(os.path.join(root, rel), "rb") as fh:
            data = plistlib.load(fh)
        return data if isinstance(data, dict) else None
    except Exception:  # bozuk plist türlü türlü hata atar; hepsi "okunamadı"
        return None


def android_permissions(text):
    """uses-permission* adları; tools:node="remove" olan satır izin istemez. XML yorumları ayrıştırıcıda düşer."""
    out = set()
    for el in ET.fromstring(text).iter():
        if isinstance(el.tag, str) and el.tag.startswith("uses-permission") and el.get(TOOLS_NS + "node") != "remove":
            out.add(el.get(ANDROID_NS + "name") or "?")
    return out


def check_device_access(root, rules, state):
    d = rules["device"]
    found = []

    def bad(rel, detail):
        found.append(finding("Y5-DEVICE", "violation", rel, 0, detail))

    def compare(rel, declared, entries, what):
        for n in sorted(declared - set(entries)):
            bad(rel, "%s without a recorded reason: %s" % (what, n))
        for n in sorted(set(entries) - declared):
            bad(rel, "recorded %s is no longer declared: %s" % (what, n))
        for n in sorted(declared & set(entries)):
            e = entries[n]
            if not e.get("why", "").strip() or not e.get("text", "").strip():
                bad(rel, "%s has no reason or no evidence text: %s" % (what, n))
            elif e["text"] not in (read_text(os.path.join(root, e["file"])) or ""):
                bad(rel, "%s has no code behind it: %s (\"%s\" not in %s)" % (what, n, e["text"], e["file"]))

    present = [p for p in (d["ios_plist"], d["android_manifest"], d["privacy_manifest"]) if os.path.isfile(os.path.join(root, p))]
    if not d.get("complete") and len(present) < 3:
        return found  # yalnız sentetik test depoları; gerçek kural dosyasında complete=true
    plist = read_plist(root, d["ios_plist"])
    if plist is None:
        bad(d["ios_plist"], "missing or unreadable")
    else:
        usage = {k for k in plist if re.search(r"UsageDescription$", k)}
        for rel in glob_files(root, "ios/*/Info.plist"):  # uzantıların izni de aynı kayda tabidir
            usage |= {k for k in read_plist(root, rel) or {} if re.search(r"UsageDescription$", k)}
        compare(d["ios_plist"], usage, d["ios_usage"], "iOS permission text")
        for rel in glob_files(root, d["ios_strings"]):
            names = set(re.findall(r"^\s*\"?(\w+UsageDescription)\"?\s*=", read_text(os.path.join(root, rel)) or "", re.M))
            for n in sorted(names - usage):
                bad(rel, "translated permission text without a permission: %s" % n)
    try:
        perms = android_permissions(read_text(os.path.join(root, d["android_manifest"])) or "")
        for rel in glob_files(root, "android/app/src/*/AndroidManifest.xml"):
            if rel.split("/")[3] not in ("debug", "profile", "test", "androidTest"):  # yayına girmeyen kaynak kümeleri
                perms |= android_permissions(read_text(os.path.join(root, rel)) or "")
    except ET.ParseError:
        perms = None
    if perms is None:
        bad(d["android_manifest"], "missing or unreadable")
    else:
        compare(d["android_manifest"], perms, d["android_permissions"], "Android permission")
    priv = read_plist(root, d["privacy_manifest"])
    if priv is None:
        bad(d["privacy_manifest"], "missing or unreadable")
    else:
        types = priv.get("NSPrivacyCollectedDataTypes") or []
        if priv.get("NSPrivacyTracking") is not False or priv.get("NSPrivacyTrackingDomains"):
            bad(d["privacy_manifest"], "tracking is declared")
        for t in types:
            name = t.get("NSPrivacyCollectedDataType", "?")
            if t.get("NSPrivacyCollectedDataTypeTracking") is not False:
                bad(d["privacy_manifest"], "data type is used for tracking: %s" % name)
            if t.get("NSPrivacyCollectedDataTypePurposes") != ["NSPrivacyCollectedDataTypePurposeAppFunctionality"]:
                bad(d["privacy_manifest"], "data type has a purpose other than app functionality: %s" % name)
        compare(d["privacy_manifest"], {t.get("NSPrivacyCollectedDataType", "?") for t in types}, d["collected_types"], "collected data type")
    return found


# ── Y1–Y12: kural -> koruyan test ──────────────────────────────────────────
DART_TEST = re.compile(r"\b(?:test|testWidgets)\(\s*((?:r?'(?:[^'\\\n]|\\.)*'\s*|r?\"(?:[^\"\\\n]|\\.)*\"\s*)+)")


def strip_line_comments(text, mark):
    return "\n".join("" if ln.lstrip().startswith(mark) else ln for ln in text.splitlines())


def dart_tests(text):
    """[(ad, atlanmış mı)]; bitişik dizgeler birleşir, yorum satırındaki test sayılmaz."""
    code = strip_line_comments(re.sub(r"^\s*/\*.*?\*/", "", text, flags=re.M | re.S), "//")
    ms = DART_TEST.finditer(code)
    skip = re.compile(r"\bskip:\s*(?!false\b|null\b)")
    whole = re.search(r"^@Skip\b", code, re.M) is not None or skip.search(code) is not None  # grup atlaması da sayılır
    out = []
    for m in ms:
        parts = re.findall(r"'((?:[^'\\\n]|\\.)*)'|\"((?:[^\"\\\n]|\\.)*)\"", m.group(1))
        name = re.sub(r"\\(.)", r"\1", "".join(a or b for a, b in parts))
        out.append((name, whole))
    return out


def runs(text, command):
    """Yorum olmayan bir satır komutu koşuyor ve sonucunu yutmuyor (`|| true`)."""
    pat = re.compile(re.escape(command) + r"(?![\w.-])")
    return any(pat.search(ln) and not re.search(r"\|\|\s*(?:true|:)(?:\s|$)", ln) for ln in strip_line_comments(text, "#").splitlines())


def ci_runs(text, command):
    """İş akışı, PR'da koşulsuz bir işin koşulsuz adımında tam bu komutu koşuyor mu; sonuç yutulmuyor mu.

    Bilerek dar: `if:`, `continue-on-error`, yol süzgeci ya da komuta eklenen her şey (`|| x`, `; exit 0`) sayılmaz."""
    text = "\n".join(re.sub(r"\s+#.*$", "", ln) for ln in strip_line_comments(text, "#").splitlines()) + "\n"
    on = re.search(r"^on:\s*\n((?:[ \t]+.*\n|\n)*)", text, re.M)
    pr = re.search(r"^  pull_request:[^\n]*\n((?:   .*\n|\n)*)", on.group(1), re.M) if on else None
    if not pr or re.search(r"^\s*(?:paths|paths-ignore|types|branches-ignore):", pr.group(1), re.M):
        return False
    branches = re.search(r"branches:\s*\[([^\]]*)\]", pr.group(1))
    if "branches:" in pr.group(1) and not (branches and "main" in re.split(r"[\s,'\"]+", branches.group(1))):
        return False
    call = re.compile(r"(?:-\s+)?(?:run:\s*)?(?:PYTHONDONTWRITEBYTECODE=1\s+)?(?:bash|python3 -I)\s+" + re.escape(command))
    unsafe = re.compile(r"^(?:      - |        )(?:if|continue-on-error|shell):|\bexit\s+0\b|\bset\s+\+|<<", re.M)
    for job in re.split(r"^(?=  [\w-]+:\s*$)", text.split("\njobs:\n", 1)[-1], flags=re.M):
        head, *steps = re.split(r"^(?=      - )", job, flags=re.M)
        if re.search(r"^    (?:if|continue-on-error):", job, re.M):
            continue
        if any(not unsafe.search(s) and any(call.fullmatch(ln.strip()) for ln in s.splitlines()) for s in steps):
            return True
    return False


def check_y_map(root, rules, state):
    y = rules["y_rules"]
    if not y.get("complete"):
        return []  # yalnız sentetik test depoları
    rel_map = "tool/policy/y_rules.json"
    found = []

    def bad(rel, detail):
        found.append(finding("Y-GUARD", "violation", rel, 0, detail))

    for n in range(1, 13):
        rid = "Y%d" % n
        guards = y["rules"].get(rid, {}).get("guards") or []
        if not guards:
            bad(rel_map, "%s has no guard" % rid)
        for g in guards:
            text = read_text(os.path.join(root, g["file"]))
            if text is None:
                bad(g["file"], "%s: guard file is missing" % rid)
            elif "test" in g:
                hits = [skipped for name, skipped in dart_tests(text) if name.startswith(g["test"])]
                if not g["file"].startswith("test/") or not g["file"].endswith("_test.dart"):
                    bad(g["file"], "%s: not a test file that CI runs" % rid)
                elif not hits:
                    bad(g["file"], "%s: guard test not found: %s" % (rid, g["test"]))
                elif any(hits):
                    bad(g["file"], "%s: guard test is skipped: %s" % (rid, g["test"]))
            else:
                # "via": "betik argüman" — iş akışı tam bu komutu, betik de koruyanı koşmalı.
                steps = [(g["ci"], g.get("via", g["file"]), ci_runs)] + ([(g["via"].split()[0], g["file"], runs)] if "via" in g else [])
                for host, needle, check in steps:
                    if not check(read_text(os.path.join(root, host)) or "", needle):
                        bad(host, "%s: does not run %s" % (rid, needle))
    return found


# ── Kapalı başarısızlık ────────────────────────────────────────────────────
def check_inputs(root, rules, state):
    """Eksik kaynak dosya ya da bozuk ARB sessizce "temiz" sayılmaz: ihlaldir."""
    c = rules["claims"]
    found = []
    for rel in c.get("required_files", []):
        if not os.path.isfile(os.path.join(root, rel)):
            found.append(finding("SCAN-MISSING", "violation", rel, 0, "required scan input is missing; a clean result would be meaningless"))
    for rel in glob_files(root, c["arb_glob_all_languages"]):
        text = read_text(os.path.join(root, rel)) or ""
        try:
            ok = isinstance(json.loads(text), dict)
        except ValueError:
            ok = False
        if not ok:
            found.append(finding("SCAN-PARSE", "violation", rel, 0, "ARB file is not a valid JSON object; its strings were not scanned"))
    return found


def run(root, rules_dir):
    rules = {
        "deny": load(rules_dir, "third_party_deny.json"),
        "allow": load(rules_dir, "third_party_allow.json"),
        "baseline": load(rules_dir, "third_party_baseline.json"),
        "claims": load(rules_dir, "on_device_claims.json"),
        "bank": load(rules_dir, "bank_language.json"),
        "license": load(rules_dir, "license_deny.json"),
        "encryption": load(rules_dir, "encryption_claims.json"),
        "device": load(rules_dir, "device_access.json"),
        "y_rules": load(rules_dir, "y_rules.json"),
        "known": load(rules_dir, "known_violations.json"),
    }
    state = {"inputs": {}, "facts": {}, "scanned": set(), "allowed_seen": [], "lock_names": [], "native_deps": []}
    findings = []
    findings += check_y4(root, rules, state)
    findings += check_y5(root, rules, state)
    findings += check_encryption_claims(root, rules, state)
    findings += check_device_access(root, rules, state)
    findings += check_y_map(root, rules, state)
    findings += check_y11(root, rules, state)
    findings += check_bank(root, rules, state)
    findings += check_inputs(root, rules, state)
    total = len(state["scanned"]) + state.get("native_files", 0) + (1 if state["inputs"].get("pubspec.lock") else 0)
    if total < rules["claims"].get("min_scanned_files", 0):
        findings.append(finding("SCAN-LOW", "violation", ".", 0, "only %d files scanned (minimum %d); wrong --root?" % (total, rules["claims"]["min_scanned_files"])))
    findings = apply_known(findings, rules["known"])
    order = {"violation": 0, "review": 1, "known": 2}
    findings.sort(key=lambda f: (order[f["severity"]], f["rule"], f["file"], f["line"]))
    report = {
        "ruleVersion": RULE_VERSION,
        "inputs": state["inputs"],
        "facts": state["facts"],
        "scannedFiles": total,
        "allowedPackagesSeen": state["allowed_seen"],
        "scope": {
            "covered": [
                "Y4: pubspec.lock names (deny / allow / baseline), ios Podfile(.lock), android *.gradle(.kts) direct deps, plist/manifest/gradle trace keys",
                "Y5: README.md, docs/**/*.md, tool/store_claims.json, ARB en+tr, key-based propagation to every app_*.arb",
                "Y11: SPDX-License-Identifier in the first %d lines of lib/, rust/, assets/ source files" % rules["license"]["header_lines"],
                "Bank language: en and tr hard patterns",
                "Y5: end-to-end encryption claims in every language while encrypted sync is off by default",
                "Y4/Y5: iOS permission texts, Android permissions and collected data types against tool/policy/device_access.json",
                "Y1-Y12: every rule has a guard that exists and is not skipped (tool/policy/y_rules.json)",
            ],
            "outOfScope": [
                "Y11 package licence scan (LIFE-031) runs in tool/license_check.py, tool/component_check.py and tool/android_components.sh; code provenance is not scanned",
                rules["bank"]["out_of_scope"],
                "Y5 claim scan skips historical/internal docs: " + ", ".join(rules["claims"]["out_of_scope_docs"]),
                "Runtime network traffic, compiled binaries, permissions that libraries add to the merged Android manifest",
            ],
        },
        "summary": {
            "violations": sum(1 for f in findings if f["severity"] == "violation"),
            "review": sum(1 for f in findings if f["severity"] == "review"),
            "known": sum(1 for f in findings if f["severity"] == "known"),
        },
        "findings": findings,
    }
    return report


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=os.path.dirname(HERE))
    ap.add_argument("--out", default=None)
    ap.add_argument("--rules", default=os.path.join(HERE, "policy"))
    a = ap.parse_args(argv)
    report = run(os.path.abspath(a.root), a.rules)
    for f in report["findings"]:
        print("%-9s %-13s %s:%s  %s" % (f["severity"].upper(), f["rule"], f["file"], f["line"], f["detail"]))
    s = report["summary"]
    if a.out:
        os.makedirs(a.out, exist_ok=True)
        with open(os.path.join(a.out, "policy_check.json"), "w", encoding="utf-8") as fh:
            json.dump(report, fh, indent=2, ensure_ascii=False, sort_keys=True)
            fh.write("\n")
    print("POLICY-CHECK · kural=%s · ihlal=%d · bilinen=%d · gözden-geçir=%d · dosya=%d · onDeviceAiPresent=%s" % (
        RULE_VERSION, s["violations"], s["known"], s["review"], report["scannedFiles"], str(report["facts"].get("onDeviceAiPresent")).lower()))
    return 1 if s["violations"] else 0


if __name__ == "__main__":
    sys.exit(main())
