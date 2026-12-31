#!/usr/bin/env bash
# LIFE-006 — Yerel CI eşleniği: .github/workflows/ci.yml + architecture.yml adımlarını TEK komutla yerelde koşar.
#
# Kullanım (depo kökünden ya da herhangi bir yerden):
#   tool/ci_local.sh                 PR profili (TEK KABUL KAPISI, LIFE-025): pub get · analyze · kapılar · kanca · deno · gitleaks ·
#                                    lisans · osv · mimari test · supabase SQL · rust · tam test (+kapsama) · değişen satır ≥%80 · debug APK
#   tool/ci_local.sh --quick         hızlı: pub get · analyze · kapılar · kanca · deno · gitleaks (ağır adım yok)
#   tool/ci_local.sh --main          PR profili + release AAB (imzasız) · 16 KiB ELF hizası · AAB bütçesi (main'e push eşleniği)
#   tool/ci_local.sh --dry-run       adımları ve kayıt biçimini yazar, hiçbir şeyi koşmaz
#   tool/ci_local.sh --compare-ci    bitince uzaktaki check-run sonuçlarını TEK okumayla tek satır karşılaştırır (gh gerekir; döngü yok)
#   tool/ci_local.sh --only a,b      yalnız adlı adımlar (hata ayıklama); makbuz profil=kismi(..) yazar, KABUL makbuzu sayılmaz
#   tool/ci_local.sh --out DIR      kayıt dizini (varsayılan build/ci_local/<UTC damga>)
#   tool/ci_local.sh --no-lock       ağır işleri agir-is-kilidi olmadan koş (YALNIZ kilit aracı yoksa; kayıtta "kilit=hayır")
#
# Ağır adımlar (tam test, debug APK, release AAB) `holding/bin/agir-is-kilidi calistir --` ile koşar (ortak makine kuralı,
# Düzen §10); kilit AGIR_IS_KILIDI ortam değişkeninden ya da depo yolundan yukarı doğru `holding/bin/agir-is-kilidi` aranarak
# bulunur. Bulunamazsa ağır adım ATLANMAZ, kilitsiz koşar ve kayıtta "kilit=yok" yazar (CI'da kilit zaten yoktur).
# Yeniden giriş (iç içe istek yok): AGIR_IS_KILIDI_TUTULUYOR=1 ise çağıran kilidi ZATEN tutuyordur (örn.
#   `AGIR_IS_KILIDI_TUTULUYOR=1 agir-is-kilidi calistir -- tool/ci_local.sh`); ağır adımlar kilidi yeniden istemez, kayıtta "kilit=dış".
#   Betik kilidi kendisi aldığında adımın çocuklarına da bu değişkeni verir: adım içindeki iç içe istek ikinci yuvayı beklemez.
#   UYARI: değişkeni kabukta kalıcı `export` ETME ve kilidi tutmayan bir çağrıya verme; etkisi --no-lock gibidir (kilitsiz koşu).
#
# NOT: sql/rust yerelde UNRUN ise kabul kanıtı uzak `gate-extras` işidir (.github/workflows/gate-extras.yml).
#
# Denetlenen depo: bu betiğin bulunduğu worktree (kökü betik konumundan alınır; her worktree kendi tool/ci_local.sh'ini koşar).
#
# Kayıt (OUT dizini): <adım>.log · steps.tsv (adım, durum, sn, kilit, ayrıntı) · summary.md · result.txt (ilk satır CI-LOCAL sonucu;
# --compare-ci bir CI-KARŞILAŞTIRMA satırı ekler, ama MAKBUZ HER ZAMAN result.txt'in SON satırıdır).
# MAKBUZ (son satır; PR gövdesine konur):
#   CI-LOCAL <sonuç> · profil=<p> · analyze=<n sorun> · test=<geçen>/<atlanan>/<düşen> · kapsama=<%|-> · unrun=<n>[(<adım,..>)] ·
#   skip=<n>[(..)] · süre=<sn>s · kilit=<evet|dış|hayır|yok> · out=<dizin> · taban=<8> · sha=<tam 40> · kirli=<evet|hayır>
# Sonuç sözcüğü: PASS yalnız profil pr/main, tüm adımlar koştu (unrun=0), ağaç temiz, HEAD koşu boyunca sabit. Öncelik:
#   FAIL (adım düştü · kirli ağaç · HEAD değişti/okunamadı; çıkış 1) > KISMI (--only) / HIZLI (--quick; çıkış 0, kabul DEĞİL)
#   > EKSİK (unrun>0; çıkış 2, kabul DEĞİL) > PASS (çıkış 0). PLAN = --dry-run.
# Araç kurulu değilse adım FAIL değil `UNRUN(<araç> yok)` olur ve unrun=<n> ile sonuç satırında sayılır (sessiz geçmez; araç kurulmaz).
# Adım durumları: PASS · FAIL · UNRUN · SKIP (koşul yok, örn. rust/ dizini yok) · PLAN (--dry-run).
#
# KANCA NOKTASI (LIFE-090a — Y4/Y5/Y11 otomatik denetimi): tool/ci_local.d/*.sh sırayla koşar (kapılardan sonra, ağır
# adımlardan önce). Kanca CI_LOCAL_ROOT (depo kökü) ve CI_LOCAL_OUT (kayıt dizini) alır; sıfır dışı çıkış = adım düşer.
# Çıkış kodu: 0 PASS/KISMI/HIZLI · 1 FAIL · 2 EKSİK (unrun>0) · 64 kullanım hatası · 70 depo kökü bulunamadı.
#
# Not: bu betik vault'a ve depo dışına yazmaz; yalnız OUT (varsayılan build/ci_local/, .gitignore'da) altına kayıt koyar.

set -u
set -o pipefail
export PYTHONDONTWRITEBYTECODE=1

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || exit 70
CALL_DIR="$PWD"
cd "$ROOT" || exit 70

PROFILE=pr
DRY=0
COMPARE=0
USE_LOCK=1
OUT=""
ONLY=""

while [ $# -gt 0 ]; do
  case "$1" in
    --quick) PROFILE=quick ;;
    --pr) PROFILE=pr ;;
    --main) PROFILE=main ;;
    --dry-run) DRY=1 ;;
    --compare-ci) COMPARE=1 ;;
    --no-lock) USE_LOCK=0 ;;
    --only) shift; ONLY="${1:-}"; [ -n "$ONLY" ] || { echo "--only adım listesi ister (örn. deno,secrets)" >&2; exit 64; } ;;
    --out) shift; OUT="${1:-}"; [ -n "$OUT" ] || { echo "--out bir dizin ister" >&2; exit 64; } ;;
    -h|--help) sed -n '2,41p' "$0"; exit 0 ;;
    *) echo "bilinmeyen seçenek: $1 (tool/ci_local.sh --help)" >&2; exit 64 ;;
  esac
  shift
done

# --only: bilinmeyen adı baştan 64 ile reddet (eşleşmeyen ad adım koşmadan PASS vermesin).
KNOWN_STEPS=" pubget analyze gates hooks deno secrets license osv arch_test sql rust test diff_cov apk_smoke aab_release elf_16kib "
if [ -n "$ONLY" ]; then
  IFS=, read -r -a _only_names <<< "$ONLY"
  for _n in "${_only_names[@]}"; do
    case "$KNOWN_STEPS" in *" $_n "*) ;; *) echo "bilinmeyen adım: '$_n' (geçerli:$KNOWN_STEPS)" >&2; exit 64 ;; esac
  done
fi

case "$OUT" in ""|/*) ;; *) OUT="$CALL_DIR/$OUT" ;; esac  # göreli --out çağıranın dizinine göre çözülür
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
[ -n "$OUT" ] || OUT="$ROOT/build/ci_local/$STAMP"
mkdir -p "$OUT" || { echo "kayıt dizini açılamadı: $OUT" >&2; exit 70; }
STEPS_TSV="$OUT/steps.tsv"
: > "$STEPS_TSV"

# ── Ağır iş kilidi ──────────────────────────────────────────────────────────
LOCK=""
if [ "$USE_LOCK" = 1 ]; then
  if [ -n "${AGIR_IS_KILIDI:-}" ] && [ -x "${AGIR_IS_KILIDI}" ]; then
    LOCK="$AGIR_IS_KILIDI"
  else
    d="$ROOT"
    while [ "$d" != "/" ]; do
      if [ -x "$d/holding/bin/agir-is-kilidi" ]; then LOCK="$d/holding/bin/agir-is-kilidi"; break; fi
      d="$(dirname "$d")"
    done
  fi
fi
# Yeniden giriş koruması: çağıran kilidi zaten tutuyorsa ağır adım kilidi yeniden İSTEMEZ (iç içe istek, dış sarmalayıcı
# bir yuvayı, başka iş öbür yuvayı tutarken sonsuz bekler). Kilit aracına dokunulmaz; yalnız bu betiğin isteği atlanır.
LOCK_HELD=0
[ "$USE_LOCK" = 1 ] && [ "${AGIR_IS_KILIDI_TUTULUYOR:-}" = 1 ] && LOCK_HELD=1
LOCK_LABEL="yok"
[ -n "$LOCK" ] && LOCK_LABEL="evet"
[ "$LOCK_HELD" = 1 ] && LOCK_LABEL="dış"
[ "$USE_LOCK" = 0 ] && LOCK_LABEL="hayır"

# ── Adımlar ─────────────────────────────────────────────────────────────────
step_pubget() {
  flutter pub get --enforce-lockfile || return 1
  git diff --exit-code -- pubspec.lock || return 1
  # LIFE-214: rust/ ayrı pub paketi; çözülmeden kökün analyze'ı rust/hook ve rust/test'te düşer. rust/ yoksa atlanır.
  bash tool/ci_local_rust_pubget.sh "$ROOT"
}

step_analyze() {
  flutter analyze --fatal-warnings --no-fatal-infos
}

# architecture.yml eşleniği: mimari, dürüstlük, hukuk/başlangıç sözleşmesi, katalog, Edge Functions (Deno; LIFE-195).
# Deno kurulu değilse bu adım KIRMIZI olur (CI'daki gibi; yerelde `brew install deno`).
step_gates() {
  local rc=0
  command -v rg >/dev/null 2>&1 || { echo "ripgrep (rg) gerekli: CI'daki gibi mimari kapı onu kullanır" >&2; return 1; }
  bash tool/architecture_check.sh || rc=1
  bash tool/honesty_check.sh || rc=1
  python3 -I tool/policy_check.py || rc=1
  python3 -I tool/build_settings.py source || rc=1
  PYTHONDONTWRITEBYTECODE=1 python3 -I tool/tests/test_policy_check.py || rc=1
  if command -v node >/dev/null 2>&1; then
    node --test tool/legal_site_parity.test.mjs tool/startup_measurement_contract.test.mjs supabase/ops/heartbeat/worker.test.js || rc=1
  else
    echo "node gerekli (hukuk sayfası eşliği)" >&2; rc=1
  fi
  python3 tool/tests/test_generate_catalog_locales.py || rc=1
  python3 tool/generate_catalog_locales.py --app-root . --check || rc=1
  # LIFE-195 Edge Functions (Deno) kapısı LIFE-025'ten beri ayrı `deno` adımıdır (tool/ci_local_extra.sh; deno yoksa UNRUN).
  return $rc
}

# LIFE-090a kanca noktası: tool/ci_local.d/*.sh
step_hooks() {
  local rc=0 f found=0
  for f in "$ROOT"/tool/ci_local.d/*.sh; do
    [ -e "$f" ] || continue
    found=1
    echo "== kanca: ${f#"$ROOT"/}"
    CI_LOCAL_ROOT="$ROOT" CI_LOCAL_OUT="$OUT" bash "$f" || rc=1
  done
  [ "$found" = 1 ] || echo "kanca yok (tool/ci_local.d/*.sh boş)"
  return $rc
}

step_elf() {
  local aab=build/app/outputs/bundle/release/app-release.aab
  [ -f "$aab" ] || { echo "AAB yok: $aab" >&2; return 1; }
  python3 tool/android_16kb_elf_check.py "$aab" || return 1
  python3 -c "from pathlib import Path; p = Path('$aab'); assert p.stat().st_size <= 524288000, 'AAB 500 MiB CI bütçesini aşıyor'"
}

# ── Çalıştırıcı ─────────────────────────────────────────────────────────────
TOTAL=0
FAILED=0
UNRUN_N=0
UNRUN_NAMES=""
SKIP_N=0
SKIP_NAMES=""
COVERAGE_PCT="-"
T0=$SECONDS

# run_step <ad> <ağır:0|1> <komut...>
run_step() {
  local name="$1" heavy="$2" log="$OUT/$1.log" start rc=0 lock="-" detail=""
  shift 2
  # --only: listede olmayan adım sessizce atlanmaz, hiç sayılmaz; makbuz `profil=kismi` olur (kabul makbuzu DEĞİLDİR).
  if [ -n "$ONLY" ]; then case ",$ONLY," in *",$name,"*) ;; *) return 0 ;; esac; fi
  TOTAL=$((TOTAL + 1))
  if [ "$DRY" = 1 ]; then
    [ "$heavy" = 1 ] && lock="$LOCK_LABEL"
    printf '%s\t%s\t%s\t%s\t%s\n' "$name" PLAN 0 "$lock" "-" >> "$STEPS_TSV"
    echo "  [PLAN] $name (ağır=$heavy, kilit=$lock)"
    return 0
  fi
  echo "  [..] $name"
  start=$SECONDS
  if [ "$heavy" = 1 ] && [ "$LOCK_HELD" = 1 ]; then
    lock=dış
    "$@" > "$log" 2>&1 || rc=$?
  elif [ "$heavy" = 1 ] && [ -n "$LOCK" ]; then
    lock=evet
    # Değişken yalnız kilit ALINDIKTAN sonra koşan çocuğa verilir (kilit aracının kendi ortamına değil).
    "$LOCK" calistir -- env AGIR_IS_KILIDI_TUTULUYOR=1 "$@" > "$log" 2>&1 || rc=$?
  else
    [ "$heavy" = 1 ] && lock="$LOCK_LABEL"
    "$@" > "$log" 2>&1 || rc=$?
  fi
  case "$name" in
    analyze)
      local n
      if grep -q 'No issues found' "$log"; then detail="sorun=0"
      else
        n="$(grep -cE '^[[:space:]]+(error|warning|info) •' "$log" || true)"
        # Adım düştü ama sayılacak sorun satırı yok (araç bulunamadı, çözümleme çöktü): "0" yazma, bilinmiyor de.
        if [ "$rc" -ne 0 ] && [ "${n:-0}" -eq 0 ]; then detail="sorun=?"; else detail="sorun=${n:-0}"; fi
      fi ;;
    test)
      local line p s f
      line="$(tr '\r' '\n' < "$log" | grep -E '\+[0-9]+[^:]*:' | tail -n 1)"
      p="$(printf '%s' "$line" | sed -nE 's/.*\+([0-9]+).*/\1/p')"; p="${p:-?}"
      s="$(printf '%s' "$line" | sed -nE 's/.*~([0-9]+).*/\1/p')"; s="${s:-0}"
      f="$(printf '%s' "$line" | sed -nE 's/.*-([0-9]+).*/\1/p')"; f="${f:-0}"
      detail="geçen=$p atlanan=$s düşen=$f" ;;
  esac
  local secs=$((SECONDS - start)) status=PASS
  case "$rc" in
    0) ;;
    77) status=UNRUN; UNRUN_N=$((UNRUN_N + 1)); UNRUN_NAMES="${UNRUN_NAMES:+$UNRUN_NAMES,}$name"
        detail="$(grep -E '^UNRUN\(' "$log" | tail -n 1)"; detail="${detail:-UNRUN(neden yok)}" ;;
    78) status=SKIP; SKIP_N=$((SKIP_N + 1)); SKIP_NAMES="${SKIP_NAMES:+$SKIP_NAMES,}$name"; detail="$(grep -E '^SKIP\(' "$log" | tail -n 1)" ;;
    *) status=FAIL; FAILED=$((FAILED + 1)) ;;
  esac
  # Lisans adımı: sayımlar (okunan/lisanssiz/onbellekte-yok/yasakli) adım ayrıntısına taşınır.
  if [ "$name" = license ]; then
    detail="$(grep -E '^lisans denetimi: ' "$log" | tail -n 1 | sed 's/^lisans denetimi: //')"
    [ "$status" = UNRUN ] && detail="UNRUN(lisans denetlenemedi) ${detail}"
  fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$status" "$secs" "$lock" "${detail:--}" >> "$STEPS_TSV"
  echo "  [$status] $name (${secs}s${detail:+, $detail}) → ${log#"$ROOT"/}"
}

SHA="$(git rev-parse --short=8 HEAD 2>/dev/null || echo bilinmiyor)"
FULLSHA="$(git rev-parse HEAD 2>/dev/null || echo bilinmiyor)"
DIRTY=""
[ -n "$(git status --porcelain 2>/dev/null)" ] && DIRTY="+kirli"
BASE_REF="${CI_LOCAL_BASE:-main}"
export CI_LOCAL_ROOT="$ROOT" CI_LOCAL_OUT="$OUT" CI_LOCAL_BASE="$BASE_REF"
EXTRA="bash tool/ci_local_extra.sh"

echo "ci_local · profil=$PROFILE · sha=$SHA$DIRTY · kilit=$LOCK_LABEL · out=$OUT"
[ "$DRY" = 1 ] && echo "(--dry-run: hiçbir adım koşmaz)"

run_step pubget  0 step_pubget
run_step analyze 0 step_analyze
run_step gates   0 step_gates
run_step hooks   0 step_hooks
run_step deno    0 $EXTRA deno
run_step secrets 0 $EXTRA secrets
if [ "$PROFILE" != quick ]; then
  run_step license 0 $EXTRA license
  run_step osv     0 $EXTRA osv
  run_step arch_test 0 $EXTRA arch
  run_step sql     0 $EXTRA sql
  run_step rust    1 $EXTRA rust
  # LIFE-220: iki aşama (ana paket, sonra iç içe `flutter test` açan testler) — bkz. tool/ci_local_test.sh
  # LIFE-025: kapsama (lcov) aynı koşuda toplanır; değişen satır kapısı onu okur.
  run_step test 1 env CI_LOCAL_COVERAGE_DIR="$OUT/coverage" bash tool/ci_local_test.sh
  run_step diff_cov 0 python3 -I tool/ci_local_diffcov.py --lcov "$OUT/coverage/a1.info" --lcov "$OUT/coverage/a2.info" --base "$BASE_REF" --min 80
  # Derleme, ardından pakete giren Android kitaplıklarının izin kaydı (L2-197). Ağır adım kilit aracıyla ayrı süreçte koşar: işlev olamaz.
  run_step apk_smoke 1 bash -c 'flutter build apk --debug && bash tool/android_components.sh'
fi
if [ "$PROFILE" = main ]; then
  run_step aab_release 1 env LIFEOS_UNSIGNED_PREPARATION=1 flutter build appbundle --release --dart-define=BUILD_ENV=smoke
  run_step elf_16kib 0 step_elf
fi

# ── Kayıt ───────────────────────────────────────────────────────────────────
DUR=$((SECONDS - T0))
# --only ile istenen adım bu profilde hiç koşmadıysa (örn. --quick --only license) adım koşmadan sonuç verilmez.
if [ -n "$ONLY" ] && [ "$DRY" = 0 ]; then
  for _n in "${_only_names[@]}"; do
    awk -F'\t' -v n="$_n" '$1==n{f=1} END{exit !f}' "$STEPS_TSV" || { echo "--only adımı bu profilde koşmadı: '$_n'" >&2; exit 64; }
  done
fi
# Sonuç sözcüğü: yalnız profil pr/main + tam koşu + hiç UNRUN yok → PASS. Öncelik: FAIL > KISMI/HIZLI > EKSİK > PASS.
RESULT=PASS
if [ -n "$ONLY" ]; then RESULT=KISMI
elif [ "$PROFILE" = quick ]; then RESULT=HIZLI
elif [ "$UNRUN_N" -gt 0 ]; then RESULT=EKSİK
fi
[ "$FAILED" -eq 0 ] || RESULT=FAIL
# Makbuz kirliliği ve HEAD KOŞU SONUNDA yeniden okunur: adımlar ağaçta iz bıraktıysa ya da HEAD koşu sırasında kaydıysa
# makbuz geçersizdir; sha okunamadıysa (bilinmiyor) da FAIL.
[ -n "$(git status --porcelain 2>/dev/null)" ] && DIRTY="+kirli"
KIRLI=hayır
[ -n "$DIRTY" ] && KIRLI=evet
END_FULLSHA="$(git rev-parse HEAD 2>/dev/null || echo bilinmiyor)"
SHA_NEDEN=""
[ "$KIRLI" = evet ] && SHA_NEDEN="kirli ağaç: makbuzda PASS yazılamaz (değişiklikleri commit'le, yeniden koş)"
[ "$FULLSHA" = bilinmiyor ] || [ "$END_FULLSHA" = bilinmiyor ] && SHA_NEDEN="sha okunamadı (bilinmiyor): makbuz geçersiz"
[ "$FULLSHA" != "$END_FULLSHA" ] && SHA_NEDEN="HEAD koşu sırasında değişti ($FULLSHA → $END_FULLSHA): makbuz geçersiz"
[ -n "$SHA_NEDEN" ] && RESULT=FAIL
[ "$DRY" = 1 ] && RESULT=PLAN
BASE_SHA="$(git merge-base "$BASE_REF" HEAD 2>/dev/null | cut -c1-8)"
BASE_SHA="${BASE_SHA:-yok}"

val() { awk -F'\t' -v n="$1" -v c="$2" '$1==n{print $c}' "$STEPS_TSV"; }
ANALYZE_DETAIL="$(val analyze 5)"; ANALYZE_N="${ANALYZE_DETAIL#sorun=}"; ANALYZE_N="${ANALYZE_N:--}"
TEST_DETAIL="$(val test 5)"
if [ -n "$TEST_DETAIL" ] && [ "$TEST_DETAIL" != "-" ]; then
  tp="${TEST_DETAIL#geçen=}"; tp="${tp%% *}"
  ts="${TEST_DETAIL#*atlanan=}"; ts="${ts%% *}"
  tf="${TEST_DETAIL#*düşen=}"
  TEST_LABEL="$tp/$ts/$tf"
else
  TEST_LABEL="-"
fi
LOCK_USED="$LOCK_LABEL"
if [ "$DRY" = 0 ] && [ "$PROFILE" != quick ]; then
  LOCK_USED="$(val test 4)"
fi
[ "$PROFILE" = quick ] && [ "$DRY" = 0 ] && LOCK_USED="-"   # hızlı profilde ağır adım yok
[ -n "$LOCK_USED" ] || LOCK_USED="-"                         # --only ile test adımı yoksa

if [ "$DRY" = 0 ] && [ -f "$OUT/diff_cov.log" ]; then
  cp_="$(sed -nE 's/.*= %([0-9.]+) \(eşik.*/\1/p' "$OUT/diff_cov.log" | tail -n 1)"
  [ -n "$cp_" ] && COVERAGE_PCT="%$cp_"
fi
UNRUN_LABEL="$UNRUN_N"
[ "$UNRUN_N" -gt 0 ] && UNRUN_LABEL="$UNRUN_N($UNRUN_NAMES)"

SKIP_LABEL="$SKIP_N"
[ "$SKIP_N" -gt 0 ] && SKIP_LABEL="$SKIP_N($SKIP_NAMES)"
PROFILE_LABEL="$PROFILE"
[ -n "$ONLY" ] && PROFILE_LABEL="kismi($ONLY)"   # parçalı koşu kabul makbuzu sayılmaz (sonuç KISMI)
LINE="CI-LOCAL $RESULT · profil=$PROFILE_LABEL · analyze=$ANALYZE_N · test=$TEST_LABEL · kapsama=$COVERAGE_PCT · unrun=$UNRUN_LABEL · skip=$SKIP_LABEL · süre=${DUR}s · kilit=$LOCK_USED · out=$OUT · taban=$BASE_SHA · sha=$END_FULLSHA · kirli=$KIRLI"

{
  echo "# CI-LOCAL özeti"
  echo ""
  echo "- Tarih (UTC): $STAMP"
  echo "- Depo: $ROOT"
  echo "- Commit: $SHA$DIRTY · profil: $PROFILE"
  if [ "$DRY" = 0 ]; then
    echo "- Flutter: $(flutter --version 2>/dev/null | head -n 1)"
  else
    echo "- Flutter: (dry-run: sorulmadı)"
  fi
  echo "- Makine yükü: $(uptime | sed -E 's/.*load averages?: //')"
  echo "- Ağır iş kilidi: $LOCK_LABEL${LOCK:+ ($LOCK)}"
  echo ""
  echo "| Adım | Durum | Süre (sn) | Kilit | Ayrıntı |"
  echo "|---|---|---|---|---|"
  awk -F'\t' '{printf "| %s | %s | %s | %s | %s |\n", $1, $2, $3, $4, $5}' "$STEPS_TSV"
  echo ""
  echo "$LINE"
} > "$OUT/summary.md"
: > "$OUT/result.txt"

# ── CI ile tek satır karşılaştırma (isteğe bağlı; TEK okuma, döngü yok) ────────
# Karşılaştırma satırı makbuzdan ÖNCE yazılır: result.txt'in son satırı her zaman makbuzdur.
if [ "$COMPARE" = 1 ] && [ "$DRY" = 0 ]; then
  REMOTE=""
  if command -v gh >/dev/null 2>&1; then
    REMOTE="$(gh api "repos/{owner}/{repo}/commits/$FULLSHA/check-runs" \
      --jq '[.check_runs[] | select(.name | test("Analyze|Test|architecture|APK|Debug")) | .name + "=" + (.conclusion // .status)] | join(", ")' 2>/dev/null)"
  fi
  [ -n "$REMOTE" ] || REMOTE="okunamadı (commit uzakta değil ya da gh yok)"
  CMP="CI-KARŞILAŞTIRMA · yerel $RESULT ↔ uzak: $REMOTE"
  echo "$CMP"
  echo "$CMP" >> "$OUT/result.txt"
fi
echo "$LINE" >> "$OUT/result.txt"
echo "$LINE"

[ "$DRY" = 1 ] && exit 0
[ -n "$SHA_NEDEN" ] && echo "$SHA_NEDEN" >&2
case "$RESULT" in
  PASS|KISMI|HIZLI) exit 0 ;;
  EKSİK) echo "EKSİK: $UNRUN_N adım koşmadı ($UNRUN_NAMES) — kabul makbuzu değil; araç/ortam tamamlanınca yeniden koş" >&2; exit 2 ;;
esac
exit 1
