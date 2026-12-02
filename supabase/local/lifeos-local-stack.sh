#!/usr/bin/env bash
# LIFE-013 — LifeOS YEREL Supabase stack: kurulum, sıfırlama, sözleşme testleri.
#
# Yeni Supabase projesi AÇMAZ, prod'a BAĞLANMAZ (K-39; para 0). Yalnız Docker'daki yerel stack.
# Ağır iştir: `up` ve `test` Holding'in ağır iş kilidiyle koşulur (README.md):
#   holding/bin/agir-is-kilidi calistir -- bash supabase/local/lifeos-local-stack.sh up
#
# Komutlar:
#   up      config üret → supabase start → supabase db reset (migration + seed) → migration sayımı
#   test    yalnız yerel veritabanına karşı supabase/tests/*.sql sözleşmeleri (tool/rls_contract_check.sh)
#   status  yerel stack durumu
#   down    stack'i durdur (veri silinmez; `supabase stop` yerel Docker volume'unu korur)
#
# Port aralığı: LifeOS 3100–3199 (API 3110 · DB 3111 · shadow 3114). Ayrıntı: config.template.toml.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
LOCAL_DB_URL="postgresql://postgres:postgres@127.0.0.1:3111/postgres"

# --- prod koruması: yerel değilse hiçbir şey koşmaz ---------------------------------------------
# Çevrede başka bir Supabase hedefi varsa o değer KULLANILMAZ; kontrol sonrası temizlenir.
guard_local_only() {
  local url="${SUPABASE_DB_URL:-$LOCAL_DB_URL}"
  case "$url" in
    postgresql://*@127.0.0.1:*|postgresql://*@localhost:*|postgres://*@127.0.0.1:*|postgres://*@localhost:*) ;;
    *) echo "❌ SUPABASE_DB_URL yerel değil; bu betik yalnız yerel stack'e koşar. Durduruldu." >&2; exit 3 ;;
  esac
  # Bağlantı bilgisi bu betikte yalnız sabit yerel adrestir; dışarıdan gelen değer yok sayılır.
  unset SUPABASE_URL SUPABASE_SERVICE_ROLE_KEY SUPABASE_ANON_KEY SUPABASE_ACCESS_TOKEN SUPABASE_PROJECT_REF \
        SUPABASE_PROJECT_ID SUPABASE_DB_PASSWORD
  # psql'in bağlantıyı başka yere çevirebilecek ortam değişkenleri de temizlenir.
  unset PGHOST PGHOSTADDR PGPORT PGUSER PGDATABASE PGSERVICE PGSERVICEFILE PGPASSFILE PGOPTIONS
  export SUPABASE_DB_URL="$LOCAL_DB_URL"
}

need_docker() {
  if docker info >/dev/null 2>&1; then return 0; fi
  # macOS: Docker Desktop kuruluysa arka planda aç ve en çok 3 dakika bekle.
  if [ "$(uname -s)" = "Darwin" ] && open -Ra Docker >/dev/null 2>&1; then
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

write_config() {
  # supabase/config.toml .gitignore'dadır (yerel durum); şablondan üretilir.
  if [ ! -f "$ROOT/supabase/config.toml" ]; then
    cp "$HERE/config.template.toml" "$ROOT/supabase/config.toml"
    echo "→ supabase/config.toml şablondan üretildi (git'e girmez)"
  elif ! cmp -s "$HERE/config.template.toml" "$ROOT/supabase/config.toml"; then
    echo "⚠ supabase/config.toml şablondan farklı; elle değiştirilmiş olabilir (üzerine yazılmadı)." >&2
  fi
}

count_migrations() {
  # Dosya sayısı (yalnız .sql; *.pending taslaklar uygulanmaz) ve veritabanında uygulananlar.
  local files applied
  files="$(find "$ROOT/supabase/migrations" -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')"
  applied="$(psql -X "$LOCAL_DB_URL" -tAc 'select count(*) from supabase_migrations.schema_migrations')" \
    || { echo "❌ yerel veritabanına bağlanılamadı ($LOCAL_DB_URL); stack ayakta mı, config.toml şablonla aynı mı?" >&2; exit 4; }
  echo "migration dosyası: $files · uygulanan: $applied"
  [ "$files" = "$applied" ] || { echo "❌ sayılar eşleşmiyor" >&2; exit 4; }
}

cmd="${1:-}"
cd "$ROOT"
case "$cmd" in
  up)
    guard_local_only; need_docker; write_config
    start=$(date +%s)
    supabase start
    supabase db reset --local
    count_migrations
    echo "süre: $(( $(date +%s) - start )) sn"
    ;;
  test)
    guard_local_only; need_docker
    bash "$ROOT/tool/rls_contract_check.sh"
    ;;
  status)
    guard_local_only; need_docker; supabase status
    ;;
  down)
    docker info >/dev/null 2>&1 || { echo "Docker kapalı; durdurulacak stack yok."; exit 0; }
    supabase stop
    ;;
  *)
    echo "kullanım: $0 up|test|status|down" >&2; exit 64
    ;;
esac
