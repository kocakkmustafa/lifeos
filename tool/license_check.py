#!/usr/bin/env python3
"""LIFE-025 — Dart bağımlılık lisans denetimi (ücretsiz, yerel; ağ yok).

pubspec.lock'taki `hosted` paketlerin LICENSE dosyasını pub önbelleğinden okur; copyleft / kaynak-açık
olmayan lisans metni görürse FAIL. `direct dev` bağımlılıklar uygulamaya girmez, atlanır.
İstisna: tool/license_allow.txt (satır başına paket adı, `#` yorum).

Çıkış: 0 temiz · 1 yasaklı lisans · 77 pub önbelleği yok (adım UNRUN) · 64 kullanım hatası.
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


def parse_lock(text):
    """pubspec.lock'tan (ad, sürüm, bağımlılık türü) — yalnız `source: hosted`."""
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
    return [p for p in pkgs if p.get("source") == "hosted" and "version" in p]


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

    allow = set()
    ap_path = Path(a.allow)
    if ap_path.is_file():
        for ln in ap_path.read_text(encoding="utf-8").splitlines():
            ln = ln.split("#", 1)[0].strip()
            if ln:
                allow.add(ln)

    bad, nolic, checked, missing = [], [], 0, 0
    for p in parse_lock(lock.read_text(encoding="utf-8")):
        if p.get("dependency") == "direct dev" or p["name"] in allow:
            continue
        d = cache / f"{p['name']}-{p['version']}"
        if not d.is_dir():
            missing += 1
            continue
        files = sorted(f for f in d.iterdir() if f.is_file() and re.match(r"(?i)^(licen[sc]e|copying|unlicense)", f.name))
        if not files:
            nolic.append(p["name"])
            continue
        checked += 1
        text = "\n".join(f.read_text(encoding="utf-8", errors="replace")[:20000] for f in files)
        # MPL-2.0 metni "Secondary License" olarak (A)GPL/LGPL'i ANAR; bu bir lisans değil, uyumluluk cümlesidir (dbus, nm).
        if re.match(r"\s*Mozilla\s+Public\s+License", text, re.I):
            continue
        for rx, label in DENY:
            if rx.search(text):
                bad.append((p["name"], p["version"], label))
                break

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
