# on-device Gemma 4 ↔ sqlite3 çakışması — çözüm araştırması (2026-06-01)

## Kesin bulgu
Çakışma "karşılıklı dışlama" değil — **drift çok eski (2.21.0, 19 ay)**. drift 2.32.0 zaten sqlite3 3.x'e geçti;
**drift 2.33.0 `sqlite3 ^3.1.5` ister, flutter_gemma 0.16.3 `sqlite3 ^3.3.0` ister → sqlite3 3.3.2'de buluşurlar.** Çakışma kaybolur.

| Paket | Mevcut | Gerekli |
|---|---|---|
| drift | 2.21.0 (`sqlite3 ^2.4.3`) | **2.33.0** (`sqlite3 ^3.1.5`) |
| sqlite3 | 2.9.4 | **3.3.1** |
| sqlcipher_flutter_libs | 0.6.8 | **KALDIR** (drift 2.32+ sonrası gereksiz/EOL) |
| flutter_gemma | (eklenemiyor) | **0.16.3** (`sqlite3 ^3.3.0`, Dart SDK ≥3.6.0) |

LifeOS SQLCipher kurulumu (`lib/core/database/db_factory.dart`): yalnız `PRAGMA key` + WAL + foreign_keys.
**Özel kdf_iter/cipher_page_size/cipher_compatibility YOK** → stok v4 → göç transparan, veri korunur.

## ÖNERİLEN YOL (en az risk, store-ready v1.5'i korur)
1. `drift: ^2.33.0`, `drift_dev: ^2.33.0`, `sqlite3: ^3.3.1`.
2. `sqlcipher_flutter_libs` **kaldır** + `applyWorkaroundToOpenSqlCipherOnOldAndroidVersions()` çağrılarını kaldır.
3. pubspec'e: `hooks: { user_defines: { sqlite3: { source: sqlite3mc } } }` (drift'in resmi sqlite3mc yolu).
4. DB açılışında, `PRAGMA key`'den ÖNCE: `PRAGMA cipher='sqlcipher'; PRAGMA legacy=4;`
5. `flutter_gemma: ^0.16.3` ekle; Dart SDK alt sınırını `>=3.6.0`.
6. Runtime guard: `PRAGMA cipher` boş değilse sqlite3mc aktif (migration_verifier'ı buna uyarla).

**Neden güvenli:** drift 2.21→2.33 arası kod-üretiminde/Dart API'sinde KIRICI değişiklik YOK (tamamen eklemeli).
Tek kırıcı değişiklik zaten sqlite3 2.x→3.x (hedefimiz). sqlite3 3.x native'i hooks ile otomatik bundle eder.

## Alternatifler
- **cactus** (objectbox → sqlite3 ÇAKIŞMASI YOK; Gemma 4 vision+audio+RAG+STT; verified/YC) — AMA pub.dev 1.3.0 (5 ay) vs GitHub v1.14 sürüm uçurumu + proprietary model format → prod güvenilirliği belirsiz.
- **llama_cpp_dart** (DB dep yok) — elle llama.cpp derleme + vision yok → ops yükü, "store-ready min risk" ile çelişir.
- **flutter_gemma 0.11.x** — sqlite3 dep'inden önce, ama Gemma 4 + RAG yok. Önerilmez.
- **dependency_overrides ile sqlite3 3.x zorlama** — ÖNERİLMEZ (drift 2.21 kodu 2.x API'sine yazılı, runtime kırılma riski yüksek/sessiz). Doğru çözüm override değil, drift'i yükseltmek.

## Riskler → mitigasyon (önerilen yol)
- R1 şifreli DB göçünde veri kaybı → stok ayarlar sayesinde transparan; önce kopya-DB testi, migration_verifier uyarla.
- R2 sqlite3 3.x hooks/native-assets olgunluğu → CI'de iOS+Android+macOS build doğrula; fallback: sqlcipher_flutter_libs'i koruyup yalnız drift+sqlite3'ü 3.x'e çekmek de mümkün.
- R3 Dart SDK ≥3.6.0 → Flutter yükselt, analyze+test koş.
- R4 flutter_gemma hızlı sürümlü → zaten LocalAiService arkasında; pin + entegrasyon testi.

Kaynaklar: pub.dev/drift (changelog 2.32 sqlite3 3.x), pub.dev/flutter_gemma (0.16.3), drift.simonbinder.eu/platforms/encryption (sqlite3mc + legacy=4), utelle.github.io/SQLite3MultipleCiphers, zetetic.net/sqlcipher/sqlcipher-api, pub.dev/cactus, pub.dev/llama_cpp_dart.
