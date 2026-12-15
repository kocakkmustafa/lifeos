# LifeOS yerel Supabase stack (LIFE-013)

Amaç: sunucu tarafı (migration, RLS, sözleşme testleri) **canlıya dokunmadan** yerelde denenir.
Yeni Supabase projesi açılmaz (K-39; ek ücret), canlı bağlantı bilgisi kullanılmaz. Canlı adımlar ana hesapta (H1) yapılır.

## Kurulum (tek komut)

Ağır iştir; Holding'in ağır iş kilidiyle koşulur (aynı anda en çok iki ağır iş):

```
holding/bin/agir-is-kilidi calistir -- bash supabase/local/lifeos-local-stack.sh up
```

`up` sırasıyla: `supabase/config.toml`'u denetler (dosya depoda izlenir ve tek kaynaktır; betik onu üretmez
ya da üzerine yazmaz; yoksa çıkış kodu 5 ile durur) →
`supabase start` → `supabase db reset --local` (tüm `supabase/migrations/*.sql` sırayla + `supabase/seed.sql`) →
uygulanan migration sayısını dosya sayısıyla karşılaştırır (`*.pending` taslaklar uygulanmaz).
Docker kapalıysa macOS'ta Docker Desktop'ı açar (en çok 3 dakika bekler).

| Komut | İş |
|---|---|
| `up` | kur + sıfırla + migration sayımı |
| `test` | `supabase/tests/*.sql` sözleşmelerini yerel veritabanına koşar (`tool/rls_contract_check.sh`) |
| `status` / `down` | durum / durdur (yerel volume korunur) |

## Ayarlar

- **Portlar (LifeOS 3100–3199):** API 3110 · DB 3111 · shadow 3114 · pooler 3115 (kapalı). Yerel DB: `postgresql://postgres:postgres@127.0.0.1:3111/postgres` (yalnız yerel, atılabilir parola; sır değildir).
- **Açık:** DB, REST (API), Auth. **Kapalı (yük için):** Studio, Realtime, Storage, Edge Runtime, Analytics, local SMTP. Edge function testleri gerekince ayrı bilette açılır.
- `auto_expose_new_tables = false`: yeni tablolar Data API'ye açık gelmez; `fresh_schema_grant_contract.sql` bu varsayımla yazılmıştır (açık GRANT şart).
- Postgres 17 (`major_version`); canlıyla eşleştirme H1'de `SHOW server_version` ile doğrulanır (**doğrulanmadı**).
- `pg_cron` yerel imajda varsa `20260820140000_schedule_webhook_redrive.sql` zamanlar; yoksa NOTICE verir (migration o hâliyle tasarlandı).

## Testlerin canlıya koşmadığının kanıtı

`lifeos-local-stack.sh` her komutta `guard_local_only` çalıştırır: `SUPABASE_DB_URL` 127.0.0.1/localhost değilse çıkış kodu 3 ile durur;
ardından çevredeki `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_ANON_KEY`, `SUPABASE_ACCESS_TOKEN`, `SUPABASE_PROJECT_REF` silinir ve
DB adresi sabit yerel adrese çekilir. Betik canlı bağlantı bilgisi okumaz, `supabase link` / `db push` çağırmaz.

## Bilinenler

- `supabase/drafts/*` (kota taslağı sözleşmesi) ayrı bilettedir (LIFE-018 / #345); `test` komutu yalnız `supabase/tests/` altını koşar.
- `tool/api_contract_check.sh` HTTP düzeyinde (JWT, anon sınırı) ayrıca koşar; anahtarları `supabase status`tan okur.
