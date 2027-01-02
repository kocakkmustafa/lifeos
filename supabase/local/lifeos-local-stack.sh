#!/usr/bin/env bash
# LIFE-013 — LifeOS YEREL Supabase stack: kurulum, sıfırlama, sözleşme testleri.
#
# Yeni Supabase projesi AÇMAZ, prod'a BAĞLANMAZ (K-39; para 0). Yalnız Docker'daki yerel stack.
# Ağır iştir: `up`, `test`, `functions` ve `prove` ağır iş sırasıyla koşulur (README.md):
#   python3 <kök>/holding/bin/yula-is.py agir -- bash supabase/local/lifeos-local-stack.sh up
#
# Komutlar:
#   up          config denetimi → supabase start → supabase db reset (migration + seed) → migration kanıtı
#   migrations  uygulanan liste = dosyalar mı (sürüm, ad, sıra; uygulanmış taslak) — migration_proof.py
#   test        yalnız yerel veritabanına karşı supabase/tests/*.sql sözleşmeleri (tool/rls_contract_check.sh)
#   functions   Edge Runtime'ı geçici açar, her işlevi yerel kimlikle çağırır — functions_probe.py
#   sessions    taze giriş kuralı ve oturum kapatma, gerçek belirteçlerle — sessions_probe.py
#   records     iki telefonun kayıtları, gerçek yerel sunucuyla (her tür: ekle, değiştir, sil, kesinti, geri yükleme)
#   prove       up + test + functions, iki tur; iki turun sonucu aynı değilse düşer (L2-106 kabulü)
#   status      yerel stack durumu
#   down        stack'i durdur (veri silinmez; `supabase stop` yerel Docker volume'unu korur)
#
# Docker: LIFEOS_DOCKER_CONTEXT=<ad> yalnız bu koşunun bağlamını seçer; etkin bağlam değişmez.
#
# Port aralığı: LifeOS 3100–3199 (API 3110 · DB 3111 · shadow 3114). Ayrıntı: supabase/config.toml.
# LIFE-196: supabase/config.toml depoda izlenir ve tek kaynaktır (LIFE-173'ten beri;
# işlev başına verify_jwt orada). Betik onu üretmez, kopyalamaz, üzerine yazmaz.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
PROJECT="lifeos-local" # config.toml project_id; yalnız bu projenin kapsayıcılarına dokunulur
LOCAL_DB_URL="postgresql://postgres:postgres@127.0.0.1:3111/postgres"

# --- prod koruması: yerel değilse hiçbir şey koşmaz ---------------------------------------------
# Çevrede başka bir Supabase hedefi varsa o değer KULLANILMAZ; kontrol sonrası temizlenir.
guard_local_only() {
  local url="${SUPABASE_DB_URL:-$LOCAL_DB_URL}" name
  # tool/rls_contract_check.sh ile aynı kural (LIFE-150).
  local local_url_re='^postgres(ql)?://([^@/?#,[:space:]]+@)?(127\.0\.0\.1|localhost|\[::1\])(:[0-9]{1,5})?/[A-Za-z0-9_]+$'
  if [[ ! "$url" =~ $local_url_re ]]; then
    echo "❌ SUPABASE_DB_URL yerel değil; bu betik yalnız yerel stack'e koşar. Durduruldu." >&2
    exit 3
  fi
  # Bağlantı bilgisi bu betikte yalnız sabit yerel adrestir; dışarıdan gelen değer yok sayılır.
  # Supabase CLI config.toml anahtarlarını SUPABASE_* ile ezer (ör. SUPABASE_PROJECT_ID başka bir
  # stack'i hedefletir); bu yüzden tek tek değil, hepsi silinir.
  for name in $(compgen -v SUPABASE_); do unset "$name"; done
  # psql'in bağlantıyı başka yere çevirebilecek ortam değişkenleri de temizlenir.
  unset PGHOST PGHOSTADDR PGPORT PGUSER PGDATABASE PGSERVICE PGSERVICEFILE PGPASSFILE PGOPTIONS
  export SUPABASE_DB_URL="$LOCAL_DB_URL"
}

# Kabuk temizlense de CLI .env dosyalarını kendisi yükler ve oradaki SUPABASE_* yine config.toml'u
# ezer. Böyle bir dosya varsa stack başlamaz. Yalnız dosya ve anahtar adı yazılır, değer asla.
refuse_env_files() {
  local f keys rc found=0
  for f in "$ROOT"/.env* "$ROOT"/supabase/.env* "$ROOT"/supabase/functions/.env*; do
    [ -e "$f" ] || [ -L "$f" ] || continue
    case "$f" in */.env.example) continue ;; esac
    rc=0
    keys="$(grep -aoE '^[[:space:]]*(export[[:space:]]+)?SUPABASE_[A-Za-z0-9_]*[[:space:]]*[=:]' "$f" 2>/dev/null)" || rc=$?
    [ "$rc" -eq 1 ] && continue # eşleşme yok
    found=1
    if [ "$rc" -eq 0 ]; then
      echo "❌ ${f#"$ROOT"/}: $(printf '%s\n' "$keys" | grep -oE 'SUPABASE_[A-Za-z0-9_]*' | sort -u | tr '\n' ' ')" >&2
    else
      echo "❌ ${f#"$ROOT"/}: okunamadı" >&2
    fi
  done
  if [ "$found" -ne 0 ]; then
    echo "   Bu dosyalar yerel stack'i başka bir hedefe çevirebilir; .env'siz bir çalışma ağacında koş. Durduruldu." >&2
    exit 7
  fi
}

# --- Docker hedefi: yalnız bu makinedeki soket --------------------------------------------------
# Uzak bir Docker'a (tcp://, ssh://) stack kurulmaz. Adres DOCKER_HOST ile yalnız bu sürece verilir.
local_docker() {
  local host
  if [ -n "${LIFEOS_DOCKER_CONTEXT:-}" ]; then
    host="$(docker context inspect "$LIFEOS_DOCKER_CONTEXT" --format '{{.Endpoints.docker.Host}}')" \
      || { echo "❌ Docker bağlamı yok: $LIFEOS_DOCKER_CONTEXT" >&2; exit 2; }
  elif [ -n "${DOCKER_HOST:-}" ]; then
    host="$DOCKER_HOST"
  else
    host="$(docker context inspect --format '{{.Endpoints.docker.Host}}')" \
      || { echo "❌ Docker bağlamı okunamadı." >&2; exit 2; }
  fi
  case "$host" in
    unix:///*) ;;
    *) echo "❌ Docker hedefi yerel soket değil; durduruldu." >&2; exit 3 ;;
  esac
  export DOCKER_HOST="$host"
  unset DOCKER_CONTEXT
}

need_docker() {
  local_docker
  if docker info >/dev/null 2>&1; then return 0; fi
  # macOS: bağlam seçilmediyse ve Docker Desktop kuruluysa arka planda aç, en çok 3 dakika bekle.
  if [ -z "${LIFEOS_DOCKER_CONTEXT:-}" ] && [ "$(uname -s)" = "Darwin" ] && open -Ra Docker >/dev/null 2>&1; then
    echo "→ Docker Desktop başlatılıyor…"
    open -ga Docker
    for _ in $(seq 1 36); do
      sleep 5
      docker info >/dev/null 2>&1 && return 0
    done
  fi
  echo "❌ Docker çalışmıyor. Docker Desktop (ya da colima) açılmadan yerel stack kurulmaz." >&2
  exit 2
}

own_running() { docker ps --format '{{.Names}}' | grep -x "supabase_$1_$PROJECT" >/dev/null; }

# Kapsayıcımız beklenen porttan yayınlamıyorsa orada dinleyen bizim servisimiz değildir.
own_port() { # servis iç-port dış-port
  docker port "supabase_$1_$PROJECT" "$2" | grep -E ":$3\$" >/dev/null \
    || { echo "❌ supabase_$1_$PROJECT $3 portunda değil; durduruldu." >&2; exit 6; }
}

need_own_db() {
  own_running db || { echo "❌ LifeOS yerel veritabanı ayakta değil; önce: $0 up" >&2; exit 2; }
  own_port db 5432 3111
}

need_own_api() {
  own_running kong || { echo "❌ LifeOS yerel API kapısı ayakta değil; önce: $0 up" >&2; exit 2; }
  own_port kong 8000 3110
}

port_free() {
  if (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; then
    echo "❌ port $1 dolu ve LifeOS stack'ine ait değil; durduruldu." >&2
    exit 6
  fi
}

# Servisimiz ayaktaysa portu onun olmalı, değilse port boş olmalı: başkasının servisine bağlanılmaz.
check_ports() {
  if own_running db; then own_port db 5432 3111; else port_free 3111; fi
  if own_running kong; then own_port kong 8000 3110; else port_free 3110; fi
}

check_config() {
  # Dosya yoksa ya da project_id farklıysa durur, başka yerel değişiklikte uyarır: eksik dosyayla `supabase start`
  # varsayılan ayarı kurar ve verify_jwt=false işlevler (apple-asn-v2, google-rtdn, mcp) 401 alır.
  local cfg="$ROOT/supabase/config.toml"
  if [ ! -f "$cfg" ]; then
    echo "❌ supabase/config.toml yok; depodan geri al: git checkout -- supabase/config.toml" >&2
    exit 5
  fi
  if ! grep -qx "project_id = \"$PROJECT\"" "$cfg"; then
    echo "❌ config.toml project_id \"$PROJECT\" değil; başka stack'e dokunmamak için durduruldu." >&2
    exit 5
  fi
  local rc=0
  git -C "$ROOT" diff --quiet -- supabase/config.toml 2>/dev/null || rc=$?
  if [ "$rc" -eq 1 ]; then
    echo "⚠ supabase/config.toml depodaki hâlinden farklı (yerel değişiklik); stack bu hâliyle kurulur." >&2
  fi
}

prove_migrations() { python3 -I "$HERE/migration_proof.py" "$LOCAL_DB_URL"; }

run_up() {
  check_ports
  supabase start
  need_own_db
  supabase db reset --local
  prove_migrations
}

# $1: deneme betiği · $2: sonuç satırlarının yazılacağı dosya (isteğe bağlı)
run_functions() (
  need_own_db
  need_own_api
  work="$(mktemp -d "${TMPDIR:-/tmp}/lifeos-functions.XXXXXX")"
  pid=""
  finish() {
    if [ -n "$pid" ]; then
      kill "$pid" 2>/dev/null || true
      wait "$pid" 2>/dev/null || true
    fi
    docker rm -f "supabase_edge_runtime_$PROJECT" >/dev/null 2>&1 || true
    rm -rf "$work"
  }
  trap finish EXIT
  trap 'exit 143' INT TERM
  # Kendi --env-file dosyamız bilerek: verilmezse CLI supabase/functions/.env dosyasını yükler ve oradaki
  # gerçek bir sağlayıcı anahtarı işlevlere ulaşır.
  # L2-110: ayarı eksik mağaza işlevi hiç açılmaz (503). Bu adlar uydurma değer alır: hiçbir
  # kapıyı açmaz, imza ve mağaza adımı yine reddedilir.
  for name in APPLE_BUNDLE_ID APPLE_IAP_KEY_ID APPLE_IAP_ISSUER_ID APPLE_IAP_PRIVATE_KEY \
    GOOGLE_PLAY_PACKAGE_NAME GOOGLE_PLAY_SERVICE_ACCOUNT_KEY RTDN_PUSH_AUDIENCE RTDN_PUSH_SA_EMAIL; do
    echo "$name=synthetic"
  done > "$work/synthetic.env"
  supabase functions serve --env-file "$work/synthetic.env" > "$work/serve.log" 2>&1 &
  pid=$!
  rc=0
  supabase status -o json 2>/dev/null | python3 -I "$HERE/$1" ${2:+"$2"} || rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "— Edge Runtime kaydı (son 30 satır; anahtar biçimleri gizli) —" >&2
    tail -n 30 "$work/serve.log" | sed -E 's/(eyJ|sb_)[A-Za-z0-9._-]+/[gizli]/g' >&2
  fi
  exit "$rc"
)

# Uygulama şemalarının dökümü (yetkiler dahil). \restrict satırı her dökümde rastgeledir.
dump_schema() {
  docker exec "supabase_db_$PROJECT" pg_dump -U postgres -d postgres --schema-only -n public -n '*_private' \
    | grep -vE '^\\(un)?restrict '
}

run_prove() (
  out="$(mktemp -d "${TMPDIR:-/tmp}/lifeos-prove.XXXXXX")"
  trap 'rm -rf "$out"' EXIT
  for round in 1 2; do
    echo "── tur $round/2 ──"
    mkdir "$out/$round"
    run_up
    prove_migrations > "$out/$round/migrations.txt"
    dump_schema > "$out/$round/schema.sql"
    bash "$ROOT/tool/rls_contract_check.sh"
    run_functions functions_probe.py "$out/$round/functions.txt"
  done
  if ! diff -r "$out/1" "$out/2" >&2; then
    echo "❌ ikinci tur birinciden farklı" >&2
    exit 1
  fi
  lines="$(wc -l < "$out/1/schema.sql" | tr -d ' ')"
  echo "✅ iki tur aynı: migration kanıtı, şema dökümü ($lines satır), işlev yanıtları"
)

cmd="${1:-}"
cd "$ROOT"
case "$cmd" in
  up)
    guard_local_only; refuse_env_files; check_config; need_docker
    start=$(date +%s)
    run_up
    echo "süre: $(( $(date +%s) - start )) sn"
    ;;
  migrations)
    guard_local_only; refuse_env_files; need_docker; need_own_db
    prove_migrations
    ;;
  test)
    guard_local_only; refuse_env_files; need_docker; need_own_db
    bash "$ROOT/tool/rls_contract_check.sh"
    ;;
  functions)
    guard_local_only; refuse_env_files; check_config; need_docker
    run_functions functions_probe.py
    ;;
  sessions)
    guard_local_only; refuse_env_files; check_config; need_docker
    run_functions sessions_probe.py
    ;;
  records)
    guard_local_only; refuse_env_files; check_config; need_docker; need_own_db; need_own_api
    LIFEOS_LOCAL_ANON_KEY="" LIFEOS_LOCAL_SERVICE_KEY=""
    while IFS='=' read -r name value; do
      value="${value%\"}"; value="${value#\"}"
      case "$name" in
        ANON_KEY) LIFEOS_LOCAL_ANON_KEY="$value" ;;
        SERVICE_ROLE_KEY) LIFEOS_LOCAL_SERVICE_KEY="$value" ;;
      esac
    done < <(supabase status -o env 2>/dev/null)
    export LIFEOS_LOCAL_ANON_KEY LIFEOS_LOCAL_SERVICE_KEY LIFEOS_LOCAL_RECORDS="http://127.0.0.1:3110"
    flutter test test/core/sync/record_sync_kinds_test.dart "${@:2}"
    ;;
  prove)
    guard_local_only; refuse_env_files; check_config; need_docker
    start=$(date +%s)
    run_prove
    echo "süre: $(( $(date +%s) - start )) sn"
    ;;
  status)
    guard_local_only; refuse_env_files; check_config; need_docker; supabase status
    ;;
  down)
    guard_local_only; local_docker
    docker info >/dev/null 2>&1 || { echo "Docker kapalı; durdurulacak stack yok."; exit 0; }
    supabase stop --project-id "$PROJECT"
    ;;
  *)
    echo "kullanım: $0 up|migrations|test|functions|sessions|records|prove|status|down" >&2; exit 64
    ;;
esac
