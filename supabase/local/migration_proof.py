#!/usr/bin/env python3
"""L2-106 — uygulanan migration listesi ile depodaki dosyaların eşleşme kanıtı.

Yalnız sayıyı değil sürüm + ad listesini ve uygulama sırasını karşılaştırır; uygulanmış
taslağı (`*.pending`) adıyla söyler. Yalnız yerel (loopback) veritabanını OKUR.

Kullanım: python3 -I supabase/local/migration_proof.py <veritabanı adresi> [migrations dizini]
Çıkış: 0 eşleşiyor · 1 eşleşmiyor (her fark ayrı satır) · 2 okunamadı · 3 adres yerel değil
"""
import os
import pathlib
import re
import subprocess
import sys

# tool/ci_local_extra.sh ve tool/rls_contract_check.sh ile aynı kural (YENİ-65, LIFE-150).
LOCAL_URL = re.compile(
    r"postgres(ql)?://([^@/?#,\s]+@)?(127\.0\.0\.1|localhost|\[::1\])(:[0-9]{1,5})?/[A-Za-z0-9_]+")
# Supabase CLI yalnız bu adı uygular; diğer *.sql dosyalarını sessizce atlar.
MIGRATION = re.compile(r"([0-9]+)_(.*)\.sql")
CREATED = re.compile(
    r"\bcreate\s+(?:or\s+replace\s+)?(function|table)\s+(?:if\s+not\s+exists\s+)?"
    r"([a-z_][a-z0-9_]*)\.([a-z_][a-z0-9_]*)", re.I)
# Uygulama sırası: satırı ekleyen işlemin numarası (xmin), aynı işlemdeyse satırın yeri (ctid).
# `order by version` sırayı kanıtlamaz, kendisi üretir; tek başına ctid de yetmez, çünkü uzun
# bir satır yeni sayfaya geçince sonraki kısa satır önceki sayfadaki boşluğa yazılabilir.
HISTORY = "select version || '|' || coalesce(name, '') from supabase_migrations.schema_migrations "\
          " order by xmin::text::bigint, ctid"


def psql(url, sql):
    env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
    return subprocess.run(["psql", "-X", url, "-v", "ON_ERROR_STOP=1", "-tAc", sql],
                          env=env, capture_output=True, text=True)


def created_objects(text):
    text = re.sub(r"--[^\n]*", "", text)
    return {(kind.lower(), f"{schema}.{name}".lower()) for kind, schema, name in CREATED.findall(text)}


def draft_stem(name):
    stem = re.sub(r"(\.sql)?(\.pending)?$", "", name)
    return re.sub(r"^(DRAFT|[0-9]+)_", "", stem, flags=re.I).lower()


def compare(files, applied, drafts):
    """files: dizindeki *.sql adları · applied: [(sürüm, ad)] uygulama sırasıyla · drafts: *.pending adları."""
    problems, expected = [], []
    for name in sorted(files):
        match = MIGRATION.fullmatch(name)
        if not match:
            problems.append(f"CLI bu adı uygulamaz (<sürüm>_<ad>.sql değil): {name}")
        elif match.group(1) in {v for v, _ in expected}:
            problems.append(f"aynı sürüm iki dosyada: {name}")
        else:
            expected.append((match.group(1), match.group(2)))
    for version, name in expected:
        if (version, name) not in applied:
            problems.append(f"uygulanmamış: {version}_{name}.sql")
    stems = {draft_stem(d): d for d in drafts}
    for version, name in applied:
        if draft_stem(name) in stems:
            problems.append(f"TASLAK uygulanmış: {stems[draft_stem(name)]} (sürüm {version}, ad {name})")
        elif (version, name) not in expected:
            problems.append(f"dosyası olmayan uygulanmış migration: {version}_{name}")
    if not problems and applied != expected:
        at = next(i for i, pair in enumerate(expected) if applied[i:i + 1] != [pair])
        problems.append(f"uygulama sırası farklı; ilk fark {at + 1}. sırada: beklenen "
                        f"{'_'.join(expected[at])}, uygulanan {'_'.join(applied[at])}")
    return problems


def main(argv):
    if len(argv) not in (2, 3):
        print(__doc__, file=sys.stderr)
        return 64
    url = argv[1]
    if not LOCAL_URL.fullmatch(url):
        print("❌ veritabanı adresi yerel (loopback) değil; çalıştırılmadı.", file=sys.stderr)
        return 3
    folder = pathlib.Path(argv[2]) if len(argv) == 3 else \
        pathlib.Path(__file__).resolve().parent.parent / "migrations"
    files = [p.name for p in folder.glob("*.sql")]
    drafts = sorted(p.name for p in folder.glob("*.pending"))
    if not files:
        print(f"❌ migration dosyası yok: {folder}", file=sys.stderr)
        return 2

    out = psql(url, HISTORY)
    if out.returncode != 0:
        print("❌ uygulanan migration listesi okunamadı; stack ayakta mı?", file=sys.stderr)
        return 2
    applied = [tuple(line.split("|", 1)) for line in out.stdout.splitlines() if line]
    problems = compare(files, applied, drafts)

    # Geçmiş tablosuna yazılmadan uygulanan taslak: yalnız taslakta tanımlı nesne var mı?
    active = {o for f in files for o in created_objects((folder / f).read_text(encoding="utf-8"))}
    for draft in drafts:
        only = sorted(created_objects((folder / draft).read_text(encoding="utf-8")) - active)
        if not only:
            continue
        names = {"function": "select n.nspname || '.' || p.proname from pg_proc p "
                             "join pg_namespace n on n.oid = p.pronamespace",
                 "table": "select n.nspname || '.' || c.relname from pg_class c "
                          "join pg_namespace n on n.oid = c.relnamespace where c.relkind in ('r','p')"}
        # Adlar [a-z0-9_.] ile sınırlı (CREATED); tırnak kaçışı gerekmez.
        rows = " union all ".join(
            f"select '{kind} ' || x from ({query}) q(x) where x in "
            f"({','.join(repr(n) for k, n in only if k == kind)})"
            for kind, query in names.items() if any(k == kind for k, _ in only))
        found = psql(url, rows)
        if found.returncode != 0:
            print("❌ taslak nesneleri sorgulanamadı", file=sys.stderr)
            return 2
        for line in sorted(filter(None, found.stdout.splitlines())):
            problems.append(f"TASLAK nesnesi veritabanında: {draft} → {line}")

    print(f"migration dosyası: {len(files)} · uygulanan: {len(applied)} · hariç tutulan taslak: {len(drafts)}")
    for problem in problems:
        print(f"❌ {problem}", file=sys.stderr)
    if not problems:
        print("✅ sürüm, ad ve uygulama sırası dosyalarla aynı; taslak uygulanmamış")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
