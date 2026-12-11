#!/usr/bin/env python3
"""LIFE-025 — değişen satırlarda kapsama kapısı (varsayılan ≥ %80).

lcov tracefile(lar)ını (flutter test --coverage çıktısı) `git diff -U0 <taban>...HEAD` ile kesiştirir:
yalnız lib/**/*.dart içinde EKLENEN/DEĞİŞEN ve lcov'da ölçülen (DA kaydı olan) satırlar sayılır.
Üretilmiş dosyalar (*.g.dart, *.freezed.dart, lib/l10n/app_localizations*.dart) hariç.
Birden çok lcov dosyası birleştirilir (aynı satır için en yüksek isabet).

Kullanım: ci_local_diffcov.py --lcov A.info [--lcov B.info] [--base main] [--min 80] [--repo .]
Çıkış: 0 eşik sağlandı (ya da ölçülen değişen satır yok) · 1 eşik altı · 77 lcov yok/taban yok (UNRUN) · 64 kullanım.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

EXCLUDE = re.compile(r"(\.g\.dart|\.freezed\.dart)$|^lib/l10n/app_localizations.*\.dart$")


def parse_lcov(paths):
    """{dosya: {satır: isabet}} — birden çok izlemede en yüksek isabet."""
    cov = {}
    for p in paths:
        cur = None
        for line in Path(p).read_text(encoding="utf-8", errors="replace").splitlines():
            if line.startswith("SF:"):
                cur = cov.setdefault(line[3:].strip(), {})
            elif line.startswith("DA:") and cur is not None:
                parts = line[3:].split(",")
                if len(parts) >= 2 and parts[0].isdigit() and parts[1].lstrip("-").isdigit():
                    ln, hits = int(parts[0]), int(parts[1])
                    cur[ln] = max(cur.get(ln, 0), hits)
            elif line.startswith("end_of_record"):
                cur = None
    return cov


def parse_diff(text):
    """git diff -U0 çıktısından {dosya: {eklenen satır no: satır metni}} (yalnız lib/*.dart)."""
    out, cur, nl = {}, None, 0
    for line in text.splitlines():
        if line.startswith("+++ "):
            f = line[4:].strip()
            cur = f[2:] if f.startswith("b/") else None
            if cur is not None and not (cur.startswith("lib/") and cur.endswith(".dart")):
                cur = None
            if cur is not None and EXCLUDE.search(cur):
                cur = None
            if cur is not None:
                out.setdefault(cur, {})
        elif line.startswith("@@") and cur is not None:
            m = re.search(r"\+(\d+)", line)
            nl = int(m.group(1)) if m else 0
        elif cur is not None and line.startswith("+") and not line.startswith("+++"):
            out[cur][nl] = line[1:]
            nl += 1
    return out


def _countable(text):
    """lcov'da hiç yer almayan dosyada hangi satırlar kapsanmamış sayılır: boş/yorum/yönerge olmayanlar."""
    s = text.strip()
    return bool(s) and not s.startswith(("//", "import ", "export ", "part ", "library ")) and s not in ("{", "}", "};", ");")


def normalize(path, repo):
    p = path.replace("\\", "/")
    r = str(repo).replace("\\", "/").rstrip("/") + "/"
    return p[len(r):] if p.startswith(r) else p


def evaluate(cov, changed, repo=".", minimum=80.0):
    """→ (ölçülen, isabetli, yüzde|None, eksik {dosya: [satırlar]})."""
    cov = {normalize(k, repo): v for k, v in cov.items()}
    measured = hit = 0
    missing = {}
    for f, lines in sorted(changed.items()):
        c = cov.get(f)
        if c is None:
            # lcov'da hiç yok = hiçbir test yüklemedi: değişen kod satırları KAPSANMAMIŞ sayılır (sessiz atlanmaz).
            for ln in sorted(lines):
                if _countable(lines[ln]):
                    measured += 1
                    missing.setdefault(f, []).append(ln)
            continue
        for ln in sorted(lines):
            if ln in c:
                measured += 1
                if c[ln] > 0:
                    hit += 1
                else:
                    missing.setdefault(f, []).append(ln)
    pct = (100.0 * hit / measured) if measured else None
    return measured, hit, pct, missing


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lcov", action="append", default=[])
    ap.add_argument("--base", default="main")
    ap.add_argument("--min", type=float, default=80.0)
    ap.add_argument("--repo", default=".")
    a = ap.parse_args()

    files = [p for p in a.lcov if Path(p).is_file()]
    if not files:
        print("kapsama dosyası yok (test adımı koşmadı ya da --coverage üretmedi)", file=sys.stderr)
        return 77
    mb = subprocess.run(["git", "-C", a.repo, "merge-base", a.base, "HEAD"], capture_output=True, text=True)
    if mb.returncode != 0 or not mb.stdout.strip():
        print(f"taban {a.base} bulunamadı", file=sys.stderr)
        return 77
    diff = subprocess.run(["git", "-C", a.repo, "diff", "-U0", "--no-color", f"{mb.stdout.strip()}..HEAD", "--", "lib"],
                          capture_output=True, text=True)
    if diff.returncode != 0:
        print("git diff düştü", file=sys.stderr)
        return 1
    measured, hit, pct, missing = evaluate(parse_lcov(files), parse_diff(diff.stdout), a.repo, a.min)
    if pct is None:
        print("değişen ölçülebilir satır yok (lib/ dışı ya da yalnız yorum/üretilmiş dosya) → kapı geçer")
        return 0
    for f, lns in missing.items():
        print(f"  kapsanmayan: {f}:{','.join(map(str, lns[:15]))}{'…' if len(lns) > 15 else ''}")
    print(f"değişen satır kapsaması: {hit}/{measured} = %{pct:.1f} (eşik %{a.min:g})")
    return 0 if pct + 1e-9 >= a.min else 1


if __name__ == "__main__":
    sys.exit(main())
