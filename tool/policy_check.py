#!/usr/bin/env python3
"""LIFE-090a dilim 1 — otomatik politika denetimi: Y4 (reklam/analitik SDK), Y5 ("cihazda AI" iddiası),
Y11 (kaynak başlığı lisans izi) ve banka dili.

Koşu: python3 -I tool/policy_check.py [--root <depo>] [--out <klasör>] [--rules <klasör>]
Yalnız standart kütüphane, ağ yok. Çıkış 1 yalnız kesin ihlalde ("violation");
"review" sınıfı bulgu yazılır ama kırmaz. Kurallar: tool/policy/*.json.
"""
import argparse
import fnmatch
import hashlib
import json
import os
import re
import sys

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
            found.append(finding("Y4-NEW", "review", lock_rel, ln, "package outside baseline and allow list: %s" % n))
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
        "known": load(rules_dir, "known_violations.json"),
    }
    state = {"inputs": {}, "facts": {}, "scanned": set(), "allowed_seen": [], "lock_names": [], "native_deps": []}
    findings = []
    findings += check_y4(root, rules, state)
    findings += check_y5(root, rules, state)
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
            ],
            "outOfScope": [
                "Y11 package licence scan (LIFE-031) and code provenance",
                rules["bank"]["out_of_scope"],
                "Y5 claim scan skips historical/internal docs: " + ", ".join(rules["claims"]["out_of_scope_docs"]),
                "Runtime network traffic, compiled binaries, Gradle transitive dependencies",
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
