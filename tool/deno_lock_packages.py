#!/usr/bin/env python3
"""Edge Function kilit dosyalarındaki (deno.lock) paketleri osv-scanner'ın kendi liste biçimine çevirir (yalnız stdlib, ağ yok).

osv-scanner deno.lock okumaz. Kullanım: python3 -I tool/deno_lock_packages.py <supabase/functions> <çıktı dizini>
Her fonksiyon için paketi varsa `<çıktı dizini>/<fonksiyon>.json` yazar ve o yolu stdout'a basar; paketi olmayanı stderr'de adıyla söyler.

Çıkış: 0 tamam · 1 okunamayan kilit, kilitsiz fonksiyon ya da sorgulanamayan kaynak (jsr, uzak adres) · 64 kullanım hatası.
"""
import json
import re
import sys
from pathlib import Path

# `ad@sürüm`, eş bağımlılıkla `ad@sürüm_eş@sürüm`; kapsamlı ad `@kapsam/ad`.
KEY = re.compile(r"(?P<name>(?:@[^/@\s]+/)?[^/@\s]+)@(?P<version>\d+\.\d+\.\d+[^_@\s]*)(?:_\S*)?")


def packages(lock):
    """Kilitteki npm paketleri; hakkında soru sorulamayan her şey ValueError."""
    data = json.loads(lock.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or data.get("version") != "5":
        raise ValueError("kilit biçimi 5 değil; betik bu biçim için yazıldı")
    for kind in ("jsr", "remote", "redirects"):
        if data.get(kind):
            raise ValueError(f"`{kind}` kaynaklı paket osv.dev'de sorgulanamaz")
    npm = data.get("npm", {})
    if not isinstance(npm, dict):
        raise ValueError("`npm` bölümü okunamadı")
    if not npm and data.get("specifiers"):
        raise ValueError("paket isteniyor ama `npm` bölümü boş")
    found = set()
    for key in npm:
        match = KEY.fullmatch(key)
        if not match:
            raise ValueError(f"paket adı okunamadı: {key}")
        found.add((match["name"], match["version"]))
    return sorted(found)


def main(argv):
    if len(argv) != 2 or not Path(argv[0]).is_dir():
        print(__doc__, file=sys.stderr)
        return 64
    base, out = Path(argv[0]), Path(argv[1])
    out.mkdir(parents=True, exist_ok=True)
    rc = 0
    folders = {p.parent for name in ("index.ts", "deno.lock") for p in base.rglob(name)}
    if not folders:
        print(f"deno.lock: {base} altında fonksiyon yok", file=sys.stderr)
        return 1
    for folder in sorted(folders):
        name = str(folder.relative_to(base))
        try:
            found = packages(folder / "deno.lock")
        except (OSError, ValueError) as error:
            print(f"❌ {name}/deno.lock: {error}", file=sys.stderr)
            rc = 1
            continue
        if not found:
            print(f"deno.lock: {name} uzak paket kullanmıyor", file=sys.stderr)
            continue
        target = out / (name.replace("/", "_") + ".json")
        rows = [{"package": {"name": n, "version": v, "ecosystem": "npm"}} for n, v in found]
        target.write_text(json.dumps({"results": [{"packages": rows}]}), encoding="utf-8")
        print(f"deno.lock: {name} {len(found)} paket", file=sys.stderr)
        print(target)
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
