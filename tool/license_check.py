#!/usr/bin/env python3
"""LIFE-025 — Dart bağımlılık lisans denetimi (ücretsiz, yerel; ağ yok).

pubspec.lock'taki `hosted` paketlerin LICENSE dosyasını pub önbelleğinden okur; copyleft / kaynak-açık
olmayan ya da TANINMAYAN lisans metni görürse FAIL (L2-197: bilinmeyen lisans sessizce geçmez).
`direct dev` bağımlılıklar uygulamaya girmez, atlanır. Paketin iç klasörlerindeki lisans dosyaları (taşıdığı
üçüncü taraf kodu) yalnız DENY listesiyle ve MPL için taranır.
İstisna: tool/license_allow.txt (satır başına `paket` ya da `paket LİSANS`, `#` sonrası gerekçe). `paket LİSANS`
yalnız o lisansı bağışlar; paket başka bir lisansa geçerse yine düşer.

Çıkış: 0 temiz · 1 yasaklı ya da tanınmayan lisans · 77 pub önbelleği yok (adım UNRUN) · 64 kullanım hatası.
"""
import argparse
import os
import re
import sys
from pathlib import Path

DENY = [
    (re.compile(r"GNU\s+AFFERO\s+GENERAL\s+PUBLIC\s+LICENSE", re.I), "AGPL"),
    (re.compile(r"GNU\s+LESSER\s+GENERAL\s+PUBLIC\s+LICENSE", re.I), "LGPL"),
    (re.compile(r"GNU\s+LIBRARY\s+GENERAL\s+PUBLIC\s+LICENSE", re.I), "LGPL-2.0"),
    (re.compile(r"Attribution[-\s]+Non-?Commercial|Creative\s+Commons[^\n]{0,80}Non-?Commercial", re.I), "CC-NC"),
    (re.compile(r"GNU\s+GENERAL\s+PUBLIC\s+LICENSE", re.I), "GPL"),
    (re.compile(r"Server\s+Side\s+Public\s+License", re.I), "SSPL"),
    (re.compile(r"Commons\s+Clause", re.I), "Commons-Clause"),
    (re.compile(r"Business\s+Source\s+License", re.I), "BSL"),
]
# Yalnız paketin kendi lisans dosyasında aranır.
DENY_OWN = [
    (re.compile(r"Mozilla\s+Public\s+License", re.I), "MPL-2.0"),
    (re.compile(r"Eclipse\s+Public\s+License", re.I), "EPL"),
    (re.compile(r"European\s+Union\s+Public\s+Licen[cs]e", re.I), "EUPL"),
    (re.compile(r"Common\s+Development\s+and\s+Distribution\s+License", re.I), "CDDL"),
    (re.compile(r"Attribution[-\s]+Share-?Alike", re.I), "CC-BY-SA"),
    (re.compile(r"Attribution[-\s]+No-?Deriv", re.I), "CC-ND"),
    (re.compile(r"Open\s+Software\s+License", re.I), "OSL"),
    (re.compile(r"\b[AL]?GPL[-\s]?(?:v|version\s*)?[23]", re.I), "GPL-ADI"),
    (re.compile(r"non-?commercial\s+(?:use|purposes?)|(?:may|must)\s+not\s+(?:re)?distribute", re.I), "KISITLI"),
    (re.compile(r"PolyForm|Elastic\s+License|Functional\s+Source\s+License", re.I), "SOURCE-AVAILABLE"),
]
KNOWN = [
    re.compile(r"Permission\s+is\s+hereby\s+granted,\s+free\s+of\s+charge", re.I),  # MIT
    re.compile(r"\A\s*(?:The\s+)?MIT(?:\s+License)?\s*(?:\(MIT\))?\s*$", re.I | re.M),
    re.compile(r"Apache\s+License,?\s+Version\s+2\.0", re.I),
    re.compile(r"Redistribution\s+and\s+use", re.I),  # BSD
    re.compile(r"Permission\s+to\s+use,\s+copy,\s+modify,\s+and(?:/or)?\s+distribute", re.I),  # ISC, 0BSD
    re.compile(r"This\s+is\s+free\s+and\s+unencumbered\s+software", re.I),  # Unlicense
    re.compile(r"SIL\s+OPEN\s+FONT\s+LICENSE", re.I),
    re.compile(r"\bCC0\s+1\.0\s+Universal", re.I),
]
LICENCE_FILE = re.compile(r"(?i)^(licen[sc]e|copying|unlicense)")
NOT_PACKAGED = {"example", "test", "integration_test", ".dart_tool", "build"}


def packages(text):
    """pubspec.lock'taki her paket: ad, sürüm, kaynak, bağımlılık türü."""
    pkgs, cur = [], None
    for line in text.splitlines():
        m = re.match(r"^  ([A-Za-z0-9_]+):\s*$", line)
        if m:
            cur = {"name": m.group(1)}
            pkgs.append(cur)
            continue
        if cur is None:
            continue
        m = re.match(r'^    (dependency|source|version):\s*"?([^"\n]+)"?\s*$', line)
        if m:
            cur[m.group(1)] = m.group(2).strip()
        m = re.match(r'^      (path|relative):\s*"?([^"\n]+)"?\s*$', line)
        if m:
            cur["at_" + m.group(1)] = m.group(2).strip()
    return pkgs


def parse_lock(text):
    """pubspec.lock'tan (ad, sürüm, bağımlılık türü) — yalnız `source: hosted`."""
    return [p for p in packages(text) if p.get("source") == "hosted" and "version" in p]


def foreign(text):
    """pub.dev ve Flutter SDK dışından gelen (git, path, okunamayan) paketler → [(ad, yer)]: lisansı okunamaz, sessizce geçmez.

    Yer, yalnız depo içindeki klasör için `path:<klasör>`; izin satırı tam bu yeri yazar (paket başka yere taşınırsa düşer)."""
    out = []
    for p in packages(text):
        if p.get("source") in ("hosted", "sdk") and "version" in p:
            continue
        inside = p.get("source") == "path" and p.get("at_relative") == "true" and ".." not in p.get("at_path", "..").split("/")
        out.append((p["name"], f"path:{p['at_path']}" if inside else "?"))
    return out


def first(rules, text):
    # MPL-2.0 metni "Secondary License" olarak (A)GPL/LGPL'i ANAR; bu bir lisans değil, uyumluluk cümlesidir (dbus, nm).
    if re.match(r"\s*Mozilla\s+Public\s+License", text, re.I):
        return "MPL-2.0"
    return next((label for rx, label in rules if rx.search(text)), None)


def judge(text):
    """Paketin kendi lisans metni → yasaklı etiketi, "TANINMAYAN" ya da None (izinli)."""
    return first(DENY + DENY_OWN, text) or (None if any(rx.search(text) for rx in KNOWN) else "TANINMAYAN")


def read(path):
    return path.read_text(encoding="utf-8", errors="replace")  # tamamı: üçüncü taraf bildirimi sonda durur


def judge_nested(pkg):
    """Paketin içinde taşınan üçüncü taraf kodunun lisans dosyalarındaki ilk yasaklı etiket ya da None."""
    for f in sorted(pkg.rglob("*")):
        parts = f.relative_to(pkg).parts
        if len(parts) > 1 and not NOT_PACKAGED & set(parts) and LICENCE_FILE.match(f.name) and f.is_file():
            label = first(DENY, read(f))
            if label:
                return label
    return None


def read_allow(path):
    """→ (tümüyle bağışlanan adlar, {ad: bağışlanan tek lisans})."""
    whole, only = set(), {}
    if path.is_file():
        for ln in path.read_text(encoding="utf-8").splitlines():
            words = ln.split("#", 1)[0].split()
            if len(words) == 2:
                only[words[0]] = words[1]
            elif words:
                whole.add(" ".join(words))
    return whole, only


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lock", default="pubspec.lock")
    ap.add_argument("--cache", default=None, help="pub önbellek kökü (varsayılan: $PUB_CACHE ya da ~/.pub-cache)")
    ap.add_argument("--allow", default=str(Path(__file__).with_name("license_allow.txt")))
    a = ap.parse_args()

    lock = Path(a.lock)
    if not lock.is_file():
        print(f"kilit dosyası yok: {lock}", file=sys.stderr)
        return 64
    cache = Path(a.cache or os.environ.get("PUB_CACHE") or Path.home() / ".pub-cache") / "hosted" / "pub.dev"
    if not cache.is_dir():
        print(f"pub önbelleği yok: {cache}", file=sys.stderr)
        return 77

    allow, allow_only = read_allow(Path(a.allow))

    bad, nolic, checked, missing = [], [], 0, 0
    for p in parse_lock(lock.read_text(encoding="utf-8")):
        # `direct dev` de okunur: aynı paket bir çalışma zamanı paketinin de bağımlılığı olabilir, kilit bunu göstermez.
        if p["name"] in allow:
            continue
        d = cache / f"{p['name']}-{p['version']}"
        if not d.is_dir():
            missing += 1
            continue
        files = sorted(f for f in d.iterdir() if f.is_file() and LICENCE_FILE.match(f.name))
        if not files:
            nolic.append(p["name"])
            continue
        checked += 1
        label = judge("\n".join(read(f) for f in files)) or judge_nested(d)
        if label and allow_only.get(p["name"]) != label:
            bad.append((p["name"], p["version"], label))

    for n, place in foreign(lock.read_text(encoding="utf-8")):
        if n not in allow and (place == "?" or allow_only.get(n) != place):
            bad.append((n, "?", "KAYNAK (git/path; pub.dev dışı paketin lisansı okunamaz)"))
    for n, v, lab in bad:
        print(f"YASAK lisans: {n} {v} → {lab}")
    for n in nolic:
        print(f"lisans dosyası yok: {n}")
    # Son satır adım ayrıntısı olarak steps.tsv'ye taşınır (sessiz PASS yok: eksik sayılar görünür).
    print(f"lisans denetimi: okunan={checked} lisanssiz={len(nolic)} onbellekte-yok={missing} yasakli={len(bad)}")
    if bad:
        return 1
    if nolic or missing:
        # Denetlenemeyen paket varsa PASS değil UNRUN (allow listesiyle gerekçeli istisna verilebilir).
        print("denetlenemeyen paket var: pub get koşmadı ya da LICENSE dosyası yok (tool/license_allow.txt ile gerekçeli istisna)", file=sys.stderr)
        return 77
    return 0


if __name__ == "__main__":
    sys.exit(main())
