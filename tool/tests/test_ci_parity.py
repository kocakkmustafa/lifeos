#!/usr/bin/env python3
"""L2-020 — uzak CI ↔ yerel kapı eşlik sözleşmesi (yalnız stdlib; flutter/ağ yok).

Kaynak: `tool/ci_local.d/README.md` içindeki üç tablo. Düşer:
  - bir iş akışı işinin haritada satırı yoksa (ya da satır var, iş yoksa),
  - iş akışının çağırdığı bir betiği yerel kapı çağırmıyorsa,
  - bir test dosyası uzakta ve yerelde tam bir kez koşmuyorsa ve listelenmiş sapma değilse,
  - koşulla atlanan vaka taşıyan bir dosya listede yoksa.

Kullanım: python3 -I tool/tests/test_ci_parity.py [depo kökü]
"""
import fnmatch
import os
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else __file__).resolve()
if len(sys.argv) <= 1:
    ROOT = ROOT.parents[2]

SKIP_DIRS = {'build', 'target', 'node_modules', 'Pods', 'ephemeral', '__pycache__'}
# Betik başvurusu olup yerel karşılığı gerekmeyenler (yalnız iş özeti yazar).
REPORT_ONLY = {'tool/ci_test_summary.sh'}
# Yalnız uzak işin dosya listesini parçalara böler; yerel kapı listenin tamamını bölmeden
# koşar. Betiği bu sözleşme aşağıda kendisi çalıştırır.
SPLIT_ONLY = {'tool/split_tests.py'}

errors = []


def read(path):
    return (ROOT / path).read_text(encoding='utf-8')


def code(text):
    """Yorum satırları atılmış satırlar."""
    return [l for l in text.splitlines() if not l.lstrip().startswith('#')]


def table(readme, title):
    """`### <title>` altındaki tablonun satırları (başlık ve ayırıcı hariç)."""
    m = re.search(r'^### ' + re.escape(title) + r'\n(.*?)(?=^#|\Z)', readme, re.M | re.S)
    if not m:
        errors.append(f'README tablosu yok: {title}')
        return []
    rows = [l for l in m.group(1).splitlines() if l.startswith('|')][2:]
    return [[c.strip() for c in l.strip('|').split('|')] for l in rows]


def bare(cell):
    return cell.strip('`')


IF_FALSE = r'if:\s*(false|\$\{\{\s*false\s*\}\})\s*(#.*)?$'


def live(job):
    """İşin gerçekten koşan metni: `if: false` iş boştur, `if: false` adım atılır."""
    if re.search(r'^    ' + IF_FALSE, job, re.M):
        return ''
    head, *steps = re.split(r'^(?=      - )', job, flags=re.M)
    off = re.compile(r'^(      - |        )' + IF_FALSE, re.M)
    return head + ''.join(s for s in steps if not off.search(s))


def job_blocks(text):
    text = '\n'.join(code(text)) + '\n'
    body = text.split('\njobs:\n', 1)[1]
    parts = re.split(r'^  ([A-Za-z0-9_-]+):\s*$', body, flags=re.M)
    return dict(zip(parts[1::2], parts[2::2]))


readme = read('tool/ci_local.d/README.md')
workflows = {p.name: p.read_text(encoding='utf-8')
             for p in sorted((ROOT / '.github/workflows').glob('*.y*ml'))}
ci_local = read('tool/ci_local.sh')
local_files = ['tool/ci_local.sh', 'tool/ci_local_extra.sh', 'tool/ci_local_test.sh'] + sorted(
    str(p.relative_to(ROOT)) for p in (ROOT / 'tool/ci_local.d').glob('*.sh'))
local_lines = [l for f in local_files for l in code(read(f))]
live_jobs = {name: {j: live(b) for j, b in job_blocks(t).items()} for name, t in workflows.items()}
remote_lines = [l for blocks in live_jobs.values() for b in blocks.values() for l in b.splitlines()]

# ── 1. iş haritası ──────────────────────────────────────────────────────────
known = set(re.search(r'^KNOWN_STEPS=" (.*) "$', ci_local, re.M).group(1).split())
jobs = {f'{name}:{job}' for name, text in workflows.items() for job in job_blocks(text)}
mapped = {}
for row in table(readme, 'İş haritası'):
    key = bare(row[0])
    if key in mapped:
        errors.append(f'haritada iki kez: {key}')
    mapped[key] = (row[1], row[2])
for key in sorted(jobs - set(mapped)):
    errors.append(f'işin yerel adımı ya da sapma satırı yok: {key}')
for key, (local, note) in sorted(mapped.items()):
    if key not in jobs and not key.startswith('harici:'):
        errors.append(f'haritadaki iş iş akışlarında yok: {key}')
    if local == 'YOK':
        if not note:
            errors.append(f'YOK satırında neden yazmıyor: {key}')
        continue
    steps = re.findall(r'`([^`]+)`', local)
    if not steps:
        errors.append(f'yerel adım adı yok: {key}')
    for step in steps:
        if step not in known:
            errors.append(f'bilinmeyen yerel adım `{step}`: {key}')

SCRIPT = re.compile(r'\b((?:tool|scripts|rust)/[A-Za-z0-9_./-]+\.(?:sh|py|mjs))\b')
referenced = lambda lines: {s for l in lines for s in SCRIPT.findall(l)}
for script in sorted(referenced(remote_lines) - referenced(local_lines) - REPORT_ONLY - SPLIT_ONLY):
    # test dosyaları aşağıda sayılır; rust/gates.sh ci_local_extra.sh içinden çağrılır.
    errors.append(f'iş akışı çağırıyor, yerel kapı çağırmıyor: {script}')

# ── 2. test dosyaları ───────────────────────────────────────────────────────
PATTERNS = ('*_test.dart', '*_test.ts', '*_test.py', 'test_*.py', 'test_*.sh',
            '*.test.mjs', '*.test.js', '*.test.ts', '*_contract.sql', '*Tests.swift')
files = []
for base, dirs, names in os.walk(ROOT):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS and not d.startswith('.')]
    for n in names:
        rel = os.path.relpath(os.path.join(base, n), ROOT).replace(os.sep, '/')
        if rel.startswith('supabase/tests/') and n.endswith('.sql') \
                or any(fnmatch.fnmatchcase(n, p) for p in PATTERNS):
            files.append(rel)
files.sort()

# Parçalar: iş akışının kendi find satırı ve bölme betiği (tool/split_tests.py).
ci = live_jobs['ci.yml']
test_job = ci.get('test', '')
dart = sorted(f for f in files if f.startswith('test/') and f.endswith('_test.dart'))
shards = {f: 0 for f in dart}
SPLIT = 'tool/split_tests.py'
FIND = "find test -name '*_test.dart' -xtype f | LC_ALL=C sort > all_tests.txt"
DIVIDE = f'python3 -I {SPLIT} --part "$SHARD" --of "$SHARD_TOTAL" < all_tests.txt > shard_tests.txt'
matrix = re.findall(r'^          - \{ shard: (\d+), label: ([^}]+?) \}$', test_job, re.M)
# Zorunlu kontrol adları: `main` kuralları bu altı adı harfiyle ister.
REQUIRED = [f'shard {i}/6' for i in range(1, 7)]
# Parça listesinin gerçekten koşulduğu satırlar harfi harfine; başka `flutter test` satırı olamaz.
RUN = ['mapfile -t files < shard_tests.txt',
       'flutter test --coverage --reporter compact "${files[@]}" 2>&1 | tee test.log']
runs = [l.strip() for l in test_job.splitlines() if re.match(r'\s*(mapfile|flutter test)\b', l)]
commands = [l.strip() for l in test_job.splitlines()]
# `shard_tests.txt` yalnız bölme satırında yazılır.
writes = [l for l in commands if re.search(r'>\s*shard_tests\.txt', l)]
env_ok = all(l in commands for l in ('SHARD: ${{ matrix.shard }}',
                                     'SHARD_TOTAL: ${{ strategy.job-total }}'))
if FIND not in commands or writes != [DIVIDE] or not matrix or runs != RUN or not env_ok:
    errors.append('ci.yml test işi: parça bölme ya da koşma satırları tanınmıyor (sözleşmeyi güncelle)')
else:
    numbers = [int(n) for n, _ in matrix]
    labels = [label for _, label in matrix]
    total = len(matrix)
    if numbers != list(range(1, total + 1)):
        errors.append(f'ci.yml test işi: parça numaraları 1..{total} değil: {numbers}')
    if labels[:6] != REQUIRED or len(set(labels)) != total \
            or '    name: Test (${{ matrix.label }})' not in test_job.splitlines():
        errors.append('ci.yml test işi: zorunlu kontrol adları "Test (shard 1/6)".."(shard 6/6)" değişmiş')

    def divide(names, part, weights=None):
        cmd = [sys.executable, '-I', str(ROOT / SPLIT), '--part', str(part), '--of', str(total)]
        if weights:
            cmd += ['--weights', str(weights)]
        out = subprocess.run(cmd, input=''.join(f + '\n' for f in names),
                             capture_output=True, text=True)
        if out.returncode:
            errors.append(f'{SPLIT}: {out.stderr.strip() or out.returncode}')
        return out.stdout.split()

    for part in numbers:
        for f in divide(dart, part):
            shards[f] = shards.get(f, 0) + 1
    for f, n in shards.items():
        if n != 1:
            errors.append(f'{n} parçada: {f}')
    # Ağırlığı olmayan yeni dosya ve tabloda kalmış silinmiş dosya bölmeyi bozamaz.
    new, gone = 'test/zz_new_file_test.dart', 'test/zz_gone_file_test.dart'
    with tempfile.TemporaryDirectory() as tmp:
        table_path = pathlib.Path(tmp) / 'weights.tsv'
        table_path.write_text(f'900\t{gone}\n', encoding='utf-8')
        probe = [f for part in numbers for f in divide(dart + [new], part, table_path)]
    if sorted(probe) != sorted(dart + [new]):
        errors.append(f'{SPLIT}: yeni ya da silinmiş dosyayla parçalar listeye eşit değil')
goldens_job = len(re.findall(r'flutter test [^\n|]*test/goldens\b', ci.get('goldens', '')))

TAG_LINES = [l for l in code(read('tool/ci_local_test.sh')) if re.match(r'\s*"\$FLUTTER" test ', l)]
partition = (len(TAG_LINES) == 2 and '--exclude-tags "$TAG"' in TAG_LINES[0]
             and '--tags "$TAG"' in TAG_LINES[1])
if not partition or not any('bash tool/ci_local_test.sh' in l for l in local_lines):
    errors.append('yerel test adımı iki tamamlayıcı aşama değil (sözleşmeyi güncelle)')


def calls(lines, path):
    """`path` kaç kez çalıştırılıyor (bash · python3 · node --test satırları)."""
    hit = re.compile(r'(?<![A-Za-z0-9_])' + re.escape(path) + r'(?![A-Za-z0-9_])')
    total = 0
    for l in lines:
        if re.search(r'\b(bash|python3|node --test)\b', l) and hit.search(l):
            total += 1
    return total


def with_nested(lines):
    """Çağrılan tool testlerinin içinden çağırdığı testler de sayılır."""
    out = list(lines)
    for f in files:
        if f.startswith('tool/tests/test_') and f.endswith('.sh') and calls(lines, f):
            out += [l for l in code(read(f)) if re.match(r'\s*python3 -I "\$ROOT/tool/tests/', l)]
    return out


remote_all, local_all = with_nested(remote_lines), with_nested(local_lines)


def step_calls(name, lines):
    """ci_local_extra.sh <ad> çağrısı sayısı."""
    return sum(1 for l in lines
               if re.search(r'(\$EXTRA|bash tool/ci_local_extra\.sh)\s+' + name + r'(?![A-Za-z0-9_|])', l))


deno_dirs = []
for l in code(read('tool/edge_functions_check.sh')):
    if l.startswith('run deno test '):
        deno_dirs += re.findall(r'"\$F/([^"]+)/"', l)
deno_remote = calls(remote_lines, 'tool/edge_functions_check.sh')
deno_local = step_calls('deno', local_lines) * calls(local_lines, 'tool/edge_functions_check.sh')


def count(f):
    if f.startswith('test/') and f.endswith('_test.dart'):
        if f.startswith('test/goldens/'):
            # Linux parçasında vakalar atlanıyorsa uzakta koşan yalnız macOS işidir.
            remote = goldens_job + (0 if 'Platform.isMacOS' in read(f) else shards[f])
        else:
            remote = shards[f]
        direct = sum(1 for l in local_lines if re.search(r'\bflutter test\b.*' + re.escape(f), l))
        return remote, int(partition) + direct
    if f.startswith('supabase/functions/') and f.endswith('_test.ts'):
        n = sum(1 for d in deno_dirs if f.startswith(f'supabase/functions/{d}/'))
        return n * deno_remote, n * deno_local
    if re.fullmatch(r'supabase/tests/[^/]+\.sql', f):
        return step_calls('sql', remote_lines), step_calls('sql', local_lines)
    if f.endswith('.swift'):
        return tuple(sum(1 for l in ls if re.search(r'\bxcodebuild\b.*\btest\b', l))
                     for ls in (remote_lines, local_lines))
    if f.startswith(('rust/test/', 'integration_test/')):
        pat = r'\bdart test\b' if f.startswith('rust/') else r'\bflutter (test|drive)\b.*integration_test'
        return tuple(sum(1 for l in ls if re.search(pat, l)) for ls in (remote_lines, local_lines))
    return calls(remote_all, f), calls(local_all, f)


rows = [(bare(r[0]), r[1], r[2]) for r in table(readme, 'Bir kez koşmayan test dosyaları')]
used = set()
for f in files:
    remote, local = count(f)
    row = next((r for r in rows if fnmatch.fnmatchcase(f, r[0])), None)
    if row:
        used.add(row[0])
        want = (int(row[1]), int(row[2]))
    else:
        want = (1, 1)
    if (remote, local) != want:
        errors.append(f'{f}: uzak {remote} / yerel {local} kez, beklenen {want[0]} / {want[1]}')
for pattern, _, _ in rows:
    if pattern not in used:
        errors.append(f'sapma satırı hiçbir dosyayla eşleşmiyor: {pattern}')

# ── 3. koşulla atlanan vakalar ──────────────────────────────────────────────
SKIP_MARK = {'.dart': r'''\bskip:|@Skip\b|markTestSkipped|\bonPlatform\b|\btestOn:|@TestOn\((?!\s*['"]vm['"]\s*\))''',
             '.ts': r'(?<![-\w])ignore:|\.ignore\('}
skipping = {f for f in files
            if os.path.splitext(f)[1] in SKIP_MARK
            and re.search(SKIP_MARK[os.path.splitext(f)[1]], read(f))}
listed = {bare(r[0]) for r in table(readme, 'Koşulla atlanan vakalar')}
for f in sorted(skipping - listed):
    errors.append(f'atlanan vaka listede yok: {f}')
for f in sorted(listed - skipping):
    errors.append(f'listede ama atlanan vakası yok: {f}')

# Paket ayarı dosyayı ya da vakayı sessizce eleyemez.
CONFIG_KEY = re.compile(r'(?:^|[{,])\s*(skip|test_on|on_os|on_platform|exclude_tags|include_tags|'
                        r'paths|filename|names|plain_names)\s*:')
for line in code(read('dart_test.yaml')):
    for key in CONFIG_KEY.findall(line.split('#')[0]):
        errors.append(f'dart_test.yaml testleri eleyen anahtar: {key}')

for e in errors:
    print(f'FAIL - {e}')
print(f'ci eşlik sözleşmesi: {len(jobs)} iş, {len(files)} test dosyası, '
      + (f'{len(errors)} sorun' if errors else 'TEMİZ'))
sys.exit(1 if errors else 0)
