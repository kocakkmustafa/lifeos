#!/usr/bin/env python3
"""L2-197 (Y11) — Dart dışı bileşenlerin izin kaydı (yalnız stdlib, ağ yok).

Okur: Swift paketleri (Package.resolved), CocoaPods (Podfile.lock), Edge Function paketleri (deno.lock ve
içe aktarmalar), pakete giren varlıklar (pubspec `assets:` + yerel klasörlerdeki yazı tipi/ses/ikili dosya) ve
`--gradle <dosya>` verilirse yayın APK'sının çözülmüş Android kitaplıkları (tool/android_components.sh üretir).

Kural: her bileşen `tool/policy/components.json` içinde lisansıyla kayıtlıdır; lisans `allowed_licences` içindedir ya da
kayıt gerekçeli istisnadır (`exception`). Kayıtsız, izinsiz ya da reklam/analitik bileşen düşürür; artık kullanılmayan
kayıt da düşürür (bayat izin kalmaz). Dart paketleri: tool/license_check.py. Cargo: rust/crate/deny.toml.

Çıkış: 0 temiz · 1 bulgu var · 64 kullanım hatası.
"""
import argparse
import hashlib
import json
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NATIVE_FILES = {".ttf", ".otf", ".ttc", ".woff", ".woff2", ".mp3", ".wav", ".caf", ".m4a", ".aac", ".ogg", ".aiff", ".mp4",
                ".so", ".a", ".dylib", ".jar", ".aar", ".wasm", ".tflite", ".onnx", ".gguf", ".traineddata"}
SKIP_DIRS = {"build", "Pods", ".gradle", ".cxx", ".symlinks", "ephemeral", "Flutter", ".git", "DerivedData"}
# Araç zincirinin kendi sarmalayıcısı: `flutter build` üretir, depoda izlenmez, uygulamaya girmez.
NOT_SHIPPED = {"android/gradle/wrapper/gradle-wrapper.jar"}


def swift_pins(root):
    """Package.resolved (sürüm 1, 2 ve 3) → {kimlik}. Okunamayan dosya ValueError."""
    out = set()
    for p in sorted((root / "ios").rglob("Package.resolved")):
        if SKIP_DIRS & set(p.relative_to(root).parts):
            continue
        data = json.loads(p.read_text(encoding="utf-8"))
        pins = data.get("pins", data.get("object", {}).get("pins"))
        if pins is None:
            raise ValueError(f"{p.relative_to(root)}: pins yok")
        out |= {str(x.get("identity") or x["package"]).lower() for x in pins}
    return out


def pods(root):
    p = root / "ios/Podfile.lock"
    if not p.is_file():
        return set()
    names = re.search(r"^PODS:\n(.*?)(?=^\S|\Z)", p.read_text(encoding="utf-8"), re.M | re.S)
    if not names:
        raise ValueError("ios/Podfile.lock: PODS bölümü yok")
    found = re.findall(r"^  - \"?([^\s\"(/]+)", names.group(1), re.M)
    return set(found) - {"Flutter"}  # Flutter motorunun kendisi


def npm_name(spec):
    """`@a/b@1.2.3_x` ya da `ws@8.1.0/sub` → `@a/b`, `ws`."""
    m = re.match(r"(@[^/@]+/[^/@]+|[^/@]+)", spec)
    if not m:
        raise ValueError(f"npm adı okunamadı: {spec}")
    return m.group(1)


IMPORT = re.compile(r"""(?:\bfrom\s*|\bimport\s*\(?\s*)["'`](npm:|jsr:|https?://)([^"'`]+)["'`]""")
SCRIPTS = {".ts", ".tsx", ".mts", ".js", ".jsx", ".mjs"}


def hooks(root):
    """pubspec `hooks: user_defines:` seçimleri → {paket:kaynak}; derleme kancası yerel kitaplığı buna göre indirir."""
    text = "\n".join(ln for ln in (root / "pubspec.yaml").read_text(encoding="utf-8").splitlines() if not ln.lstrip().startswith("#"))
    block = re.search(r"^hooks:[^\n]*\n((?:[ \t]+.*(?:\n|\Z)|\n)*)", text, re.M)
    if not block:
        return set()
    out, pkg = set(), None
    for ln in block.group(1).splitlines():
        if not ln.strip() or ln.strip() == "user_defines:":
            continue
        if m := re.match(r"^    ([\w-]+):\s*$", ln):
            pkg = m.group(1)
        elif pkg and (m := re.match(r"^      source:\s*[\"']?([\w.-]+)[\"']?\s*(?:#.*)?$", ln)):
            out.add(f"{pkg}:{m.group(1)}")
        else:
            raise ValueError(f"pubspec hooks satırı okunamadı: {ln.strip()}")
    return out


def functions(root):
    """Edge Functions: kilit dosyalarındaki HER paket (dolaylılar dahil) ve test dışı içe aktarmalar."""
    out = set()
    base = root / "supabase/functions"
    for p in sorted(base.rglob("deno.lock")):
        data = json.loads(p.read_text(encoding="utf-8"))
        out |= {npm_name(k) for k in data.get("npm", {})}
        out |= {"jsr:" + npm_name(k) for k in data.get("jsr", {})}
        out |= {re.sub(r"^https?://", "", k).split("/")[0] for k in data.get("remote", {})}
    for p in sorted(x for x in base.rglob("*") if x.suffix in SCRIPTS and x.is_file()):
        if p.stem.endswith("_test"):
            continue
        for kind, rest in IMPORT.findall(p.read_text(encoding="utf-8")):
            out.add(npm_name(rest.lstrip("/")) if kind == "npm:" else
                    "jsr:" + npm_name(rest.lstrip("/")) if kind == "jsr:" else rest.split("/")[0])
    return out


def assets(root):
    """Uygulamaya giren varlık dosyaları → {yol: sha256}. Klasör girdisi Flutter gibi bir düzey okunur; `2.0x/` gibi
    çözünürlük kopyaları da pakete girer."""
    lines = (root / "pubspec.yaml").read_text(encoding="utf-8").splitlines()
    out, inside = {}, False
    paths = []
    for ln in lines:
        if not ln.strip() or ln.lstrip().startswith("#"):
            continue
        if re.match(r"^  assets:\s*$", ln):
            inside = True
        elif inside and (m := re.match(r"^    - (?:path:\s*)?[\"']?([^\"'#]+?)[\"']?\s*(?:#.*)?$", ln)):
            paths.append(m.group(1))
        elif inside and re.match(r"^ {0,3}\S", ln):
            inside = False
        elif inside:
            raise ValueError(f"pubspec assets satırı okunamadı: {ln.strip()}")
        if re.match(r"^  fonts:\s*$", ln):
            raise ValueError("pubspec `fonts:` bölümü bu denetimde okunmuyor; önce tool/component_check.py genişletilmeli")
    for rel in paths:
        p = root / rel
        if not p.exists():
            raise ValueError(f"pubspec varlığı yok: {rel}")
        folder = p.parent if p.is_file() else p
        copies = [x for d in folder.iterdir() if d.is_dir() and re.fullmatch(r"\d+(\.\d+)?x", d.name) for x in d.iterdir()
                  if x.is_file() and (p.is_dir() or x.name == p.name)]
        for f in sorted(copies + ([p] if p.is_file() else [x for x in p.iterdir() if x.is_file()])):
            if f.name == ".DS_Store":
                continue
            out[f.relative_to(root).as_posix()] = hashlib.sha256(f.read_bytes()).hexdigest()
    for top in ("ios", "android", "assets"):
        for dp, dns, fns in os.walk(root / top):
            dns[:] = [d for d in dns if d not in SKIP_DIRS]
            for fn in fns:
                f = Path(dp, fn)
                rel = f.relative_to(root).as_posix()
                framework = any(x.endswith((".framework", ".xcframework")) for x in f.relative_to(root).parts[:-1])
                if (framework or f.suffix.lower() in NATIVE_FILES) and rel not in NOT_SHIPPED:
                    out[rel] = hashlib.sha256(f.read_bytes()).hexdigest()
    return out


GRADLE_LINE = re.compile(r"^[|\s]*[+\\]---\s+(\S.*)$")


def gradle(text):
    """`:app:dependencies --configuration releaseRuntimeClasspath` çıktısı → {grup:ad}. Boş ya da çözülmemiş ağaç ValueError."""
    if "releaseRuntimeClasspath" not in text:
        raise ValueError("releaseRuntimeClasspath çıktısı değil")
    out = set()
    for ln in text.splitlines():
        m = GRADLE_LINE.match(ln)
        if not m:
            continue
        dep = m.group(1)
        if " FAILED" in dep:
            raise ValueError(f"çözülmemiş bağımlılık: {dep}")
        if dep.startswith("project "):
            continue
        dep = dep.split(" -> ")[1] if re.search(r" -> [^\s:]+:[^\s:]+:", dep) else dep  # yerine geçen modül
        c = re.match(r"([^\s:]+):([^\s:]+)", dep)
        if not c:
            raise ValueError(f"satır okunamadı: {dep}")
        out.add(f"{c.group(1)}:{c.group(2)}")
    if not out:
        raise ValueError("hiç kitaplık okunamadı")
    return out


def judge(kind, found, register, allowed, deny):
    """→ bulgular. `found`: adlar ya da {ad: sha256}. Kayıt adı `*` ile bitebilir (yalnız gradle grupları)."""
    out, used = [], set()
    for name in sorted(found):
        key = name if name in register else next(
            (k for k in sorted(register, key=len, reverse=True) if kind == "gradle" and k.endswith("*") and name.startswith(k[:-1])), None)
        bad = next((r.pattern for r in deny if r.search(name)), None) if kind != "assets" else None
        if bad:
            out.append(f"{kind}: {name}: reklam/analitik bileşeni ({bad})")
        if key is None:
            out.append(f"{kind}: {name}: izin kaydı yok (lisansını doğrula, tool/policy/components.json'a yaz)")
            continue
        used.add(key)
        if isinstance(found, dict) and register[key].get("sha256") != found[name]:
            out.append(f"{kind}: {name}: dosya değişmiş; kaynağı ve lisansı yeniden doğrulanmalı (sha256 {found[name]})")
    for name, e in sorted(register.items()):
        if name not in used:
            out.append(f"{kind}: {name}: bayat kayıt (bileşen artık yok)")
        if e.get("licence") not in allowed and not str(e.get("exception", "")).strip():
            out.append(f"{kind}: {name}: izinsiz lisans {e.get('licence')!r} ve gerekçeli istisna yok")
        if e.get("licence") in (None, "", "UNKNOWN"):
            out.append(f"{kind}: {name}: lisansı bilinmiyor")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(HERE.parent))
    ap.add_argument("--rules", default=str(HERE / "policy"))
    ap.add_argument("--gradle", help="yalnız Android kitaplıkları: gradle bağımlılık çıktısı")
    a = ap.parse_args()
    root, rules = Path(a.root), Path(a.rules)
    reg = json.loads((rules / "components.json").read_text(encoding="utf-8"))
    deny = [re.compile(x, re.I) for x in json.loads((rules / "third_party_deny.json").read_text(encoding="utf-8"))["native_regex"]]
    allowed = set(reg["allowed_licences"])

    readers = {"gradle": lambda: gradle(Path(a.gradle).read_text(encoding="utf-8"))} if a.gradle else {
        "swift": lambda: swift_pins(root), "pods": lambda: pods(root), "hooks": lambda: hooks(root),
        "functions": lambda: functions(root), "assets": lambda: assets(root)}
    out, counts = [], []
    for kind, reader in readers.items():
        try:
            found = reader()
        except (ValueError, KeyError, OSError) as e:  # okunamayan kaynak temiz sayılmaz
            out.append(f"{kind}: okunamadı: {e}")
            continue
        counts.append(f"{kind}={len(found)}")
        out += judge(kind, found, reg.get(kind, {}), allowed, deny)
    for line in out:
        print(f"BİLEŞEN {line}")
    print(f"bileşen denetimi: {' '.join(counts)} bulgu={len(out)}")
    return 1 if out else 0


if __name__ == "__main__":
    sys.exit(main())
