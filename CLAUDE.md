# CLAUDE.md — LifeOS (Flutter app)

Ortak şirket/ürün/servis/durum bağlamı için önce [YULAlab ortak girişini](../../../AGENTS.md) oku. Teknik yöntemi model seçer; bu dosya işlem yetkisi üretmez. Yerel ürün ve güvenlik bilgileri aşağıdadır.

Offline-first kişisel yaşam işletim sistemi. Vizyon/karar bağlamı: `../VENTURE.md` + workspace defterleri (`../workspace/`).


## Mevcut mimari ve repo sözleşmesi (CI: `tool/architecture_check.sh`)

| Katman | Yol | Kural |
|---|---|---|
| App / DI | `lib/app/` | Composition root — implementasyon örneklemesine izinli TEK yer; DI yalnız `lib/app/di/` |
| Core | `lib/core/` | Servisler, config, DB, hata yönetimi, ortak widget'lar |
| Domain | `lib/domain/` | Entity + use case — **data katmanından ve Drift'ten import YASAK** |
| Data | `lib/data/` | Repository'ler, data source'lar |
| Features | `lib/features/` | Özellik modülleri (auth, brain, finance, health, routines, programs, today...) |

**Depolama:** Hive = offline-first kaynak-of-truth; Supabase = opsiyonel bulut sync (Last-Write-Wins). DB: Drift + SQLCipher.
**State:** Riverpod.

## Proje kuralları
- Ana dal **main**; iş dalı `<tür>/<BİLET>-<ad>` açılır, PR main'e gider. Kendi dalına commit/push serbesttir; birleştirme, dağıtım ve mağaza işi yalnız yetkili akıştadır.
- v2 program geçmişi `../workspace/PROGRESS.md` + `DEFTER.md`; güncel kabul/aday ayrımı ortak PROJECTS üzerinden bulunur.
- Tarihsel iCloud build sorunu için `~/lifeos_buildout` symlink çözümü kayıtlıdır (Vault `30 Deneyimler`); mevcut yolu incelemeden symlink oluşturma/taşıma yapılmaz.
