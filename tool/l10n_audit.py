#!/usr/bin/env python3
"""L2-194: one list of every visible text that is missing, falls back to English,
or stands in the code for one or two languages only.

Reads all ARB files in lib/l10n and the Dart sources in lib/. It never edits.

  python3 tool/l10n_audit.py            human readable report with counts
  python3 tool/l10n_audit.py --json     the same as JSON
  python3 tool/l10n_audit.py --check    compare with tool/l10n_audit_baseline.json;
                                        exit 1 when a number went UP (a new
                                        one-language text, a new fallback)
  python3 tool/l10n_audit.py --write-baseline   rewrite the baseline (only when
                                        a number went DOWN or a reason is given)

Kinds in the report
  arb-missing        key in English, not in the language file
  arb-same-as-en     value equals the English value (fallback in disguise);
                     proper names a language spells as English does stand one by
                     one in tool/l10n_same_names.json and count as neutral;
                     "neutral" when nothing readable is left after removing
                     placeholders, digits and symbols
  arb-plural         English has a plural form here, the language has none (or
                     misses a form its own rules need)
  arb-placeholder    placeholder set differs from English
  code-bilingual     a Dart helper `x(turkish, english)` choosing by `tr`
  code-lang-branch   `tr ? a : b`, `languageCode == 'tr'` (visible text choice)
  code-lang-table    a table of visible texts with only some languages
  code-literal       a text a person can see written in a widget as a literal
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
L10N = os.path.join(ROOT, "lib", "l10n")
LIB = os.path.join(ROOT, "lib")
BASELINE = os.path.join(ROOT, "tool", "l10n_audit_baseline.json")
SAME_NAMES = os.path.join(ROOT, "tool", "l10n_same_names.json")

# CLDR cardinal categories each language needs (besides `other`).
PLURAL_NEEDS = {
    "ar": {"one", "two", "few", "many", "other"},
    "pl": {"one", "few", "many", "other"},
    "fr": {"one", "other"},
    "es": {"one", "other"},
    "es_419": {"one", "other"},
    "pt": {"one", "other"},
    "pt_BR": {"one", "other"},
    "it": {"one", "other"},
    "de": {"one", "other"},
    "en": {"one", "other"},
    "tr": {"other"},
    "hi": {"one", "other"},
    "id": {"other"},
    "ja": {"other"},
    "ko": {"other"},
    "zh": {"other"},
    "zh_Hans": {"other"},
}

PH = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)\s*(?:,|\})")


def load_arb(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def readable(value):
    """Letters left after removing placeholders, plural syntax and symbols."""
    v = re.sub(r"\{[^{}]*\}", "", value)
    return re.sub(r"[^A-Za-zÀ-ɏЀ-ӿ؀-ۿ"
                  r"ऀ-ॿ぀-ヿ㐀-鿿가-힯]", "", v)


def plural_forms(value):
    """Plural categories used in an ICU message (outer plural only)."""
    if not re.search(r"\{\s*\w+\s*,\s*plural\s*,", value):
        return None
    return set(re.findall(r"(?:^|[\s{}])(zero|one|two|few|many|other|=\d+)\s*\{", value))


def placeholders(value):
    return set(PH.findall(value))


def arb_report():
    files = sorted(f for f in os.listdir(L10N) if f.endswith(".arb"))
    langs = {f[4:-4]: load_arb(os.path.join(L10N, f)) for f in files}
    en = langs["en"]
    keys = [k for k in en if not k.startswith("@")]
    with open(SAME_NAMES, encoding="utf-8") as f:
        names = json.load(f)
    out = {}
    for lang, d in sorted(langs.items()):
        if lang == "en":
            continue
        miss, same, neutral, plural, ph = [], [], [], [], []
        for k in keys:
            if k not in d:
                miss.append(k)
                continue
            ev, lv = en[k], d[k]
            if not isinstance(ev, str) or not isinstance(lv, str):
                continue
            if lv == ev:
                (same if readable(ev) and k not in names.get(lang, ()) else neutral).append(k)
            ep, lp = plural_forms(ev), plural_forms(lv)
            if ep is not None:
                if lp is None:
                    plural.append(k)
                else:
                    need = {c for c in PLURAL_NEEDS.get(lang, {"other"})}
                    cats = {{"=1": "one", "=2": "two"}.get(c, c) for c in lp if not c.startswith("=") or c in ("=1", "=2")}
                    if "=1" in lp and "one" in need and ("=0" in lp or "zero" in lp):
                        cats.add("zero")
                    if not need <= cats:
                        plural.append(k)
            if placeholders(ev) != placeholders(lv):
                ph.append(k)
        out[lang] = {
            "arb-missing": miss,
            "arb-same-as-en": same,
            "arb-same-neutral": neutral,
            "arb-plural": plural,
            "arb-placeholder": ph,
        }
    return len(keys), out


# ── Dart source ──────────────────────────────────────────────────────────
HELPER_DEF = re.compile(
    r"String\s+(_[A-Za-z]{1,3})\s*\(\s*String\s+\w+\s*,\s*String\s+\w+\s*\)\s*=>\s*tr\s*\?")
LANG_BRANCH = re.compile(
    r"\b(?:tr|isTr|isTurkish)\s*\?[^:\n]*:|languageCode\s*[!=]=\s*'(?:tr|en)'")
LITERAL_WIDGETS = re.compile(
    r"""\b(?:Text|SelectableText|AutoSizeText)\(\s*(?:const\s+)?(['"])((?:(?!\1).)*[A-Za-zÀ-ɏ]{3,}(?:(?!\1).)*)\1""")
LITERAL_PARAMS = re.compile(
    r"""\b(?:tooltip|labelText|hintText|helperText|semanticsLabel|semanticLabel|label|title|subtitle)\s*:\s*(?:const\s+)?(?:Text\(\s*)?(['"])((?:(?!\1).)*[A-Za-zÀ-ɏ]{3,}(?:(?!\1).)*)\1""")
TABLE_KEYS = re.compile(r"^\s*'(tr|en)'\s*:\s*[{\[(a-zA-Z_]", re.M)


def dart_files():
    for dp, dn, fn in os.walk(LIB):
        if os.sep + "l10n" in dp.replace(LIB, ""):
            continue
        for f in fn:
            if f.endswith(".dart") and not f.endswith((".g.dart", ".freezed.dart")):
                yield os.path.join(dp, f)


def looks_visible(s):
    if "$" in s and not re.search(r"[A-Za-zÀ-ɏ]{3,}\s+[A-Za-z]", s):
        return False
    if re.fullmatch(r"[A-Za-z0-9_./:\-#@\[\]()]+", s) and " " not in s:
        return False  # identifier, path, key, url
    return bool(re.search(r"[A-Za-zÀ-ɏ]{3,}", s))


def code_report():
    bilingual, branch, table, literal = {}, {}, {}, {}
    for p in dart_files():
        rel = os.path.relpath(p, ROOT)
        try:
            src = open(p, encoding="utf-8").read()
        except UnicodeDecodeError:
            continue
        helpers = HELPER_DEF.findall(src)
        n = 0
        for h in helpers:
            n += len(re.findall(r"(?<![A-Za-z0-9_])%s\(" % re.escape(h), src)) - 1
        if n > 0:
            bilingual[rel] = n
        nb = len(LANG_BRANCH.findall(src)) - len(HELPER_DEF.findall(src))
        if nb > 0:
            branch[rel] = nb
        if len(TABLE_KEYS.findall(src)) >= 2 and "'en'" in src and ("'tr'" in src) \
                and "route_rules" not in rel and "_kind.dart" not in rel \
                and "domain/" not in rel and "application/" not in rel:
            table[rel] = len(TABLE_KEYS.findall(src))
        nl = 0
        for rx in (LITERAL_WIDGETS, LITERAL_PARAMS):
            for m in rx.finditer(src):
                if looks_visible(m.group(2)):
                    nl += 1
        if nl:
            literal[rel] = nl
    return bilingual, branch, table, literal


def table_en_only():
    """Tables that hold visible text for English only (others fall back)."""
    p = os.path.join(LIB, "features", "templates", "data", "template_l10n.dart")
    res = {}
    if os.path.exists(p):
        src = open(p, encoding="utf-8").read()
        m = re.search(r"_byLang\s*=\s*\{'en':", src)
        if m:
            res[os.path.relpath(p, ROOT)] = len(re.findall(r"^\s*'[a-z0-9_]+\.[a-z]+':", src, re.M))
    return res


def build():
    total_keys, arb = arb_report()
    bil, br, tb, lit = code_report()
    rep = {
        "arb_keys": total_keys,
        "arb": {l: {k: len(v) for k, v in d.items()} for l, d in arb.items()},
        "code-bilingual": bil,
        "code-lang-branch": br,
        "code-lang-table": tb,
        "code-english-only-table": table_en_only(),
        "code-literal": lit,
    }
    rep["totals"] = {
        "arb-missing": sum(d["arb-missing"] for d in rep["arb"].values()),
        "arb-same-as-en": sum(d["arb-same-as-en"] for d in rep["arb"].values()),
        "arb-plural": sum(d["arb-plural"] for d in rep["arb"].values()),
        "arb-placeholder": sum(d["arb-placeholder"] for d in rep["arb"].values()),
        "code-bilingual": sum(bil.values()),
        "code-lang-branch": sum(br.values()),
        "code-lang-table": sum(tb.values()),
        "code-literal": sum(lit.values()),
    }
    return rep, arb


def text_report(rep, arb, detail=True):
    t = rep["totals"]
    o = ["L2-194 text audit · %d English keys · 17 ARB files" % rep["arb_keys"], ""]
    o.append("TOTALS " + " · ".join("%s %d" % (k, v) for k, v in t.items()))
    o.append("")
    o.append("ARB per language (missing / same-as-en / neutral-same / plural / placeholder)")
    for l, d in rep["arb"].items():
        o.append("  %-8s %4d / %4d / %4d / %4d / %4d" % (
            l, d["arb-missing"], d["arb-same-as-en"], d["arb-same-neutral"],
            d["arb-plural"], d["arb-placeholder"]))
    for title, key in (("Bilingual helpers (tr ? t : e) call sites", "code-bilingual"),
                       ("Other language branches", "code-lang-branch"),
                       ("Tables of visible text for some languages", "code-lang-table"),
                       ("English-only tables (others fall back)", "code-english-only-table"),
                       ("Visible literals in widgets", "code-literal")):
        o.append("")
        o.append("%s: %d in %d files" % (title, sum(rep[key].values()), len(rep[key])))
        if detail:
            for f, n in sorted(rep[key].items(), key=lambda x: -x[1]):
                o.append("  %5d  %s" % (n, f))
    if detail:
        o.append("")
        o.append("Keys: plural gaps and placeholder gaps")
        for l, d in arb.items():
            for kind in ("arb-plural", "arb-placeholder"):
                if d[kind]:
                    o.append("  %s %s: %s" % (l, kind, ", ".join(d[kind][:40])))
    return "\n".join(o)


def check(rep):
    if not os.path.exists(BASELINE):
        print("no baseline")
        return 1
    base = json.load(open(BASELINE))
    bad = []
    for l, d in rep["arb"].items():
        b = base.get("arb", {}).get(l, {})
        for k in ("arb-missing", "arb-plural", "arb-placeholder", "arb-same-as-en"):
            if d[k] > b.get(k, 0):
                bad.append("%s %s: %d > %d" % (l, k, d[k], b.get(k, 0)))
    for key in ("code-bilingual", "code-lang-branch", "code-lang-table", "code-literal"):
        bb = base.get(key, {})
        for f, n in rep[key].items():
            if n > bb.get(f, 0):
                bad.append("%s %s: %d > %d" % (key, f, n, bb.get(f, 0)))
    for b in bad:
        print("NEW:", b)
    return 1 if bad else 0


def main():
    rep, arb = build()
    if "--json" in sys.argv:
        print(json.dumps(rep, indent=1, sort_keys=True))
    elif "--check" in sys.argv:
        sys.exit(check(rep))
    elif "--write-baseline" in sys.argv:
        with open(BASELINE, "w", encoding="utf-8") as f:
            json.dump(rep, f, indent=1, sort_keys=True)
            f.write("\n")
        print("baseline written")
    else:
        print(text_report(rep, arb))


if __name__ == "__main__":
    main()
