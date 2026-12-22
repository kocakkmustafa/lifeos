#!/usr/bin/env python3
"""LIFE-025 — değişen satırlarda kapsama kapısı (varsayılan ≥ %80).

lcov tracefile(lar)ını (flutter test --coverage çıktısı) `git diff -U0 <taban>...HEAD` ile kesiştirir:
yalnız lib/**/*.dart içinde EKLENEN/DEĞİŞEN ve lcov'da ölçülen (DA kaydı olan) satırlar sayılır.
Üretilmiş dosyalar (*.g.dart, *.freezed.dart, lib/l10n/app_localizations*.dart) hariç.
Birden çok lcov dosyası birleştirilir (aynı satır için en yüksek isabet).

lcov kaydı OLMAYAN değişen dosya kapsanmamış sayılır. Tek istisna (L2-197) sabit veri `part` dosyasıdır: Dart yalnız
sabit tutan dosyaya kayıt yazmaz, veri kitaplığın koşan satırlarından okunur. Koşulların hepsi aranır (leave_out);
kesin tanınmayan her şey eskisi gibi sayılır. Dışarıda bırakılan her dosya çıktıda adıyla yazılır.

Kullanım: ci_local_diffcov.py --lcov A.info [--lcov B.info] [--base main] [--min 80] [--repo .]
Çıkış: 0 eşik sağlandı (ya da ölçülen değişen satır yok) · 1 eşik altı · 77 lcov yok/taban yok (UNRUN) · 64 kullanım.
"""
import argparse
import posixpath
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


class Unreadable(Exception):
    """Dart metni kesin olarak okunamadı → dosya dışarıda bırakılmaz."""


IDENT = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*")
NUMBER = re.compile(r"0[xX][0-9a-fA-F]+|[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?")
COMMENT_EDGE = re.compile(r"/\*|\*/")
OPERATORS = ("...?", "...", "??=", "?..", "=>", "==", "!=", "<=", "??", "?.", "..", "&&", "||", "+=", "-=", "*=", "/=", "|=", "&=")
SYMBOLS = "()[]{}<>;:,.=+-*/%&|^~!?@#"
CLOSE = {"(": ")", "[": "]", "{": "}", "${": "$}"}


def lex(src, i=0, nested=False):
    """Dart metni → ([(tür, metin)], son konum). Türler: id, num, op, str (düz dizge), istr (içinde $ olan dizge;
    içindeki kod ardından `${` … `$}` arasında gelir). Yorumlar atlanır; tanınmayan her şey Unreadable."""
    out, depth, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c in " \t\r\n":
            i += 1
        elif src.startswith("//", i):
            end = src.find("\n", i)
            i = n if end < 0 else end
        elif src.startswith("/*", i):
            i, level = i + 2, 1
            while level:
                m = COMMENT_EDGE.search(src, i)
                if not m:
                    raise Unreadable("kapanmayan yorum")
                level += 1 if m.group() == "/*" else -1
                i = m.end()
        elif c in "'\"" or (c == "r" and src[i + 1:i + 2] in ("'", '"')):
            i = _lex_string(src, i, out)
        elif m := IDENT.match(src, i):
            out.append(("id", m.group()))
            i = m.end()
        elif m := NUMBER.match(src, i):
            out.append(("num", m.group()))
            i = m.end()
        else:
            if nested and c == "}" and depth == 0:
                return out, i
            op = next((o for o in OPERATORS if src.startswith(o, i)), c)
            if op == c and c not in SYMBOLS:
                raise Unreadable(f"tanınmayan karakter: {c!r}")
            depth += (op == "{") - (op == "}")
            out.append(("op", op))
            i += len(op)
    if nested:
        raise Unreadable("kapanmayan ${")
    return out, i


def _lex_string(src, i, out):
    raw = src[i] == "r"
    i += raw
    quote = src[i] * 3 if src.startswith(src[i] * 3, i) else src[i]
    i += len(quote)
    start, code = i, []
    while not src.startswith(quote, i):
        if i >= len(src) or (len(quote) == 1 and src[i] == "\n"):
            raise Unreadable("kapanmayan dizge")
        if raw or src[i] not in "\\$":
            i += 1
        elif src[i] == "\\":
            i += 2
        elif src.startswith("${", i):
            inner, i = lex(src, i + 2, nested=True)
            code += [("op", "${"), *inner, ("op", "$}")]
            i += 1
        else:
            m = re.compile(r"[A-Za-z_][A-Za-z0-9_]*").match(src, i + 1)
            if not m:
                raise Unreadable("tek başına $")
            code += [("op", "${"), ("id", m.group()), ("op", "$}")]
            i = m.end()
    out.append(("istr" if code else "str", src[start:i]))
    out.extend(code)
    return i + len(quote)


class ConstPart:
    """Yalnız TEK `part of '<yol>';` ve üst düzey `const <ad> = <düz veri>;` tutan dosyayı okur; yoksa Unreadable.

    Düz veri: $ içermeyen dizge, sayı, true/false/null ve bunların liste, küme ve haritaları. Kurucu çağrısı, başka ada
    başvuru, işlev, getter, final, sınıf ve tanınmayan her şey reddedilir."""

    def __init__(self, src):
        self.toks, self.pos, self.names = [*lex(src)[0], ("eof", "")], 0, []
        self.take("part")
        self.take("of")
        self.path = self.take(kind="str")
        self.take(";")
        while self.toks[self.pos][0] != "eof":
            self.take("const")
            if self.toks[self.pos + 1] != ("op", "="):
                self.type_name()
            self.names.append(self.take(kind="id"))
            self.take("=")
            self.value()
            self.take(";")
        if not self.names:
            raise Unreadable("sabit yok")

    def at(self, text):
        return self.toks[self.pos] in (("op", text), ("id", text))

    def take(self, text=None, kind=None):
        tok = self.toks[self.pos]
        if (text is not None and not self.at(text)) or (kind is not None and tok[0] != kind) or tok[0] == "eof":
            raise Unreadable(f"beklenmeyen: {tok[1][:40]!r}")
        self.pos += 1
        return tok[1]

    def type_name(self):
        if self.take(kind="id") in ("final", "late", "var", "get", "set", "static", "external", "const"):
            raise Unreadable("tür değil")
        if self.at("<"):
            self.type_args()
        if self.at("?"):
            self.take()

    def type_args(self):
        self.take("<")
        self.type_name()
        while self.at(","):
            self.take()
            self.type_name()
        self.take(">")

    def value(self):
        kind, text = self.toks[self.pos]
        if kind == "str":
            while self.toks[self.pos][0] == "str":
                self.take()
        elif kind == "num" or (kind == "id" and text in ("true", "false", "null")):
            self.take()
        elif self.at("-"):
            self.take()
            self.take(kind="num")
        else:
            if self.at("const"):
                self.take()
            if self.at("<"):
                self.type_args()
            if not (self.at("[") or self.at("{")):
                raise Unreadable(f"düz veri değil: {self.toks[self.pos][1][:40]!r}")
            opener = self.take()
            while not self.at(CLOSE[opener]):
                self.value()
                if opener == "{" and self.at(":"):
                    self.take()
                    self.value()
                if not self.at(CLOSE[opener]):
                    self.take(",")
            self.take()


def split_library(toks):
    """Kitaplığın baştaki yönergeleri → (`part '<yol>';` yolları, geri kalan kod). Parça dosyası kitaplık sayılmaz."""
    parts, pos = [], 0
    while pos < len(toks) and toks[pos] in (("id", "library"), ("id", "import"), ("id", "export"), ("id", "part")):
        try:
            end = toks.index(("op", ";"), pos)
        except ValueError:
            raise Unreadable("kapanmayan yönerge") from None
        if toks[pos][1] == "part":
            if end != pos + 2 or toks[pos + 1][0] != "str":
                raise Unreadable("part yönergesi okunamadı")
            parts.append(toks[pos + 1][1])
        pos = end + 1
    return parts, toks[pos:]


READ_BEFORE = {("op", t) for t in ("...", "...?", "=>", "=", "??", ":", "${", "==", "!=", "&&", "||", "!")} | {
    ("id", t) for t in ("return", "in", "await", "yield", "throw")}
READ_AFTER = {("op", t) for t in ("[", ".", "?.")}
VALUE_END = {("op", t) for t in (";", ",", ")", "]", "}", "$}", "??", "==", "!=", "&&", "||", "!")} | READ_AFTER
FUNCTION_BODY = {("op", "=>"), ("op", "{"), ("id", "async"), ("id", "sync")}


def name_read(name, toks):
    """Ad kodda KESİN olarak okunuyor mu? Üye adı (.x), etiket (x:) ve simge okuma değildir. Aynı adla ikinci bir
    tanım ya da parametre varsa hangi değerin okunduğu bilinemez → False."""
    close, stack, holder = {}, [], {}
    for i, (kind, text) in enumerate(toks):
        if (kind, text) == ("id", name):
            holder[i] = stack[-1] if stack else None
        if kind != "op":
            continue
        if text in CLOSE:
            stack.append(i)
        elif text in CLOSE.values():
            if not stack or CLOSE[toks[stack[-1]][1]] != text:
                raise Unreadable("dengesiz ayraç")
            close[stack.pop()] = i
    if stack:
        raise Unreadable("dengesiz ayraç")
    pad = ("op", ";")

    def tok(i):
        return toks[i] if 0 <= i < len(toks) else pad

    found = False
    for i, box in holder.items():
        prev, nxt = tok(i - 1), tok(i + 1)
        if prev in {("op", t) for t in (".", "?.", "..", "?..", "#")}:
            continue
        if nxt == ("op", "=") or prev in (("op", ">"), ("op", "?")) or (prev[0] == "id" and prev not in READ_BEFORE):
            return False
        control = box is not None and tok(box - 1) in {("id", t) for t in ("for", "if", "while", "switch")}
        if box is not None and toks[box][1] == "(" and not control and tok(close[box] + 1) in FUNCTION_BODY:
            return False
        if nxt in READ_AFTER or (prev in READ_BEFORE and nxt in VALUE_END):
            found = True
        elif box is not None and toks[box][1] == "(" and prev in (("op", "("), ("op", ",")) and nxt in VALUE_END:
            # Çağrı argümanı: `f(ad)`. Gövdesiz bildirim (`void f(ad);`) ve kayıt/desen ayraçları sayılmaz.
            callee, before = tok(box - 1), tok(box - 2)
            if callee[0] == "id" and (before in READ_BEFORE or before in {("op", t) for t in (";", "{", "}", ".", "(", ",")}):
                found = True
    return found


def leave_out(cov, changed, read):
    """Kapsama kaydı üretemeyen sabit veri `part` dosyaları: {dosya: kitaplığı}. `read(yol)` metni ya da None verir.

    Koşullar: kayıt yok · yalnız sabit veri (ConstPart) · kitaplık var, dosyayı `part` ile sayıyor ve koşmuş satırı var ·
    dosyadaki HER sabit adı kitaplığın kodunda ya da öteki parçalarında okunuyor."""
    out = {}
    for f in sorted(changed):
        if f in cov:
            continue
        try:
            part = ConstPart(_text(read, f))
            lib = _resolve(f, part.path)
            if not any(hits > 0 for hits in cov.get(lib, {}).values()):
                raise Unreadable("kitaplığın koşmuş satırı yok")
            listed, code = split_library(lex(_text(read, lib))[0])
            listed = [_resolve(lib, p) for p in listed]
            if f not in listed:
                raise Unreadable("kitaplık dosyayı saymıyor")
            for other in listed:
                if other != f:
                    toks = lex(_text(read, other))[0]
                    if toks[:2] != [("id", "part"), ("id", "of")] or toks[3:4] != [("op", ";")]:
                        raise Unreadable(f"parça okunamadı: {other}")
                    code = [*code, ("op", ";"), *toks[4:]]
            if all(name_read(name, code) for name in part.names):
                out[f] = lib
        except Unreadable:
            continue
    return out


def _text(read, path):
    text = read(path)
    if text is None:
        raise Unreadable(f"okunamadı: {path}")
    return text


def _resolve(base, path):
    if ":" in path or "\\" in path or path.startswith("/") or not path.endswith(".dart"):
        raise Unreadable("göreli yol değil")
    return posixpath.normpath(posixpath.join(posixpath.dirname(base), path))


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

    def read(path):
        # Fark HEAD'e göre alınır; metin de HEAD'den okunur (çalışma ağacındaki değişiklik sonucu etkilemez).
        r = subprocess.run(["git", "-C", a.repo, "show", f"HEAD:{path}"], capture_output=True)
        try:
            return r.stdout.decode("utf-8") if r.returncode == 0 else None
        except UnicodeDecodeError:
            return None

    cov = {normalize(k, a.repo): v for k, v in parse_lcov(files).items()}
    changed = parse_diff(diff.stdout)
    for f, lib in leave_out(cov, changed, read).items():
        print(f"  dışarıda bırakıldı (yalnız sabit veri, kapsama kaydı üretmez; kitaplığı koştu: {lib}): {f}")
        del changed[f]
    measured, hit, pct, missing = evaluate(cov, changed, a.repo, a.min)
    if pct is None:
        print("değişen ölçülebilir satır yok (lib/ dışı ya da yalnız yorum/üretilmiş dosya) → kapı geçer")
        return 0
    for f, lns in missing.items():
        print(f"  kapsanmayan: {f}:{','.join(map(str, lns[:15]))}{'…' if len(lns) > 15 else ''}")
    print(f"değişen satır kapsaması: {hit}/{measured} = %{pct:.1f} (eşik %{a.min:g})")
    return 0 if pct + 1e-9 >= a.min else 1


if __name__ == "__main__":
    sys.exit(main())
