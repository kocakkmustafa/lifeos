# LIFE-P0-01 — Paket / CI / build envanteri ve 20 kritik akış haritası

Tarih: 2026-11-14 · Taban: `origin/develop` `a21c8a5c` · Uygulama 1.6.1+30 · Flutter 3.47.5 (CI), SDK `>=3.12.0 <4.0.0`
Tamamlar: vault `40 Referanslar/📑 AUDIT-01 — LifeOS (2026-11-08).md` (§5 akış listesi). Yalnız docs; üretim kodu, CI ve `pubspec.lock` değişmedi.

Kanıt kaynakları: `flutter pub get --enforce-lockfile` (lock değişmedi), `flutter pub outdated --no-dev-dependencies`, `flutter analyze --fatal-warnings --no-fatal-infos` (0 hata, 7 eski info), akış başına `flutter test --reporter compact <yol>`; ham çıktılar kurucunun scratch klasöründe (`scratch/2026-11-14-life-p0-01/`).

## 1. Paketler

Doğrudan bağımlılık 56 (dev 15 civarı ayrı). Tablo yalnız riskli/eskimiş olanları ve çekirdek yığını verir; kilitli sürüm `pubspec.lock`, "son" sütunu `pub outdated` (2026-11-14).

| Paket | pubspec | Kilitli | Son | Eskimiş | Risk notu |
|---|---|---|---|---|---|
| flutter_gemma | ^1.11.4 | 1.11.4 | — | DISCONTINUED (yerine `flutter_edge_ai`) | Yerel Gemma ("Beyne sor"); native/FFI ağır; Podfile statik xcframework özel ayarı |
| flutter_gemma_litertlm | ^1.8.6 | 1.8.6 | — | DISCONTINUED | Aynı; LiteRT-LM native |
| sentry_flutter | ^9.6.0 | 9.22.0 | 10.4.0 | evet (major) | 10.x yalnız SwiftPM; hibrit CocoaPods hattında geçiş ayrı iş |
| home_widget | ^0.7.0 | 0.7.0+1 | 0.10.0 | evet | SwiftPM desteklemiyor (CocoaPods'ta kalır); widget akışı |
| printing | ^5.13.4 | 5.14.3 | 5.15.1 | evet (minor) | SwiftPM desteklemiyor; PDF/yazdırma native |
| pdf_graphics / pdf_document / pdf_cos | ^15.0.0 | 15.0.0 | 16.0.0 | evet (major, 3 paket birlikte) | Üçü aynı sürümde kalmalı; FFI/PDFium ağır |
| permission_handler | ^12.0.1 | 12.0.3 | 13.0.2 | evet (major) | Platform izin sözleşmesi; sağlık/mikrofon akışları |
| google_fonts | ^8.1.0 | 8.1.0 | 9.0.0 | evet (major) | Çalışma anı font indirme: çevrimdışı/gizlilik etkisi |
| cupertino_icons | ^1.0.9 | 1.0.9 | 2.0.0 | evet (major) | Düşük risk |
| flutter_riverpod | ^3.4.3 | 3.4.3 | 3.5.0 | evet (minor) | Çekirdek durum yönetimi |
| go_router | ^18.1.3 | 18.1.3 | 18.1.4 | yama | Çekirdek yönlendirme |
| drift / sqlite3 (+ sqlite3mc hook) | ^2.35.2 / ^3.8.0 | 2.35.3 / 3.8.0 | 2.35.4 / 3.9.1 | yama/minor | SQLCipher uyumlu yerel DB; native/FFI ağır; `hooks.user_defines.sqlite3.source: sqlite3mc` |
| hive_ce / hive_ce_flutter | ^2.22.0 / ^2.5.0 | 2.22.0 / 2.5.0 | 2.23.3 | minor | AES kutular; Keychain okunamazsa düz açılış (ADR-0006 karar 4) |
| supabase_flutter | ^2.18.3 | 2.18.3 | güncel | hayır | Auth/bulut; canlı doğrulama dışında |
| flutter_secure_storage | ^11.2.0 | 11.2.0 | güncel | hayır | Native keystore/Keychain |
| health | ^13.3.1 | 13.3.2 | güncel | hayır | HealthKit/Health Connect native; minSdk 26 sebebi |
| record / speech_to_text | ^7.1.2 / ^7.5.0 | 7.1.2 / 7.5.0 | 7.2.0 / güncel | record minor | Ses Z-Raporu; native ses |
| awesome_notifications | ^0.12.1 | 0.12.1 | güncel | hayır | Native bildirim; rutin hatırlatıcılar |
| in_app_purchase (+storekit/+android) | ^3.3.1 / ^0.4.0 / ^0.5.0 | 3.3.1 / 0.4.10 / 0.5.0 | 0.4.17 / 0.5.5 | yama | IAP; mağaza akışı |
| local_auth, cryptography, archive, connectivity_plus, fl_chart, image_picker, record, table_calendar, url_launcher, uuid | — | — | küçük sürümler | evet (minor/yama) | Toplu yama turu adayı; ayrı bilet |

Özet: `pub outdated` doğrudan 24 paket eskimiş gösteriyor (çoğu minor/yama); major gerektirenler sentry_flutter, pdf_* (3), permission_handler, google_fonts, cupertino_icons, home_widget. Discontinued 2 paket: flutter_gemma, flutter_gemma_litertlm. Geçişli bağımlılıklarda ayrıca eskimiş çok sayıda paket var (ham çıktı scratch). `hive_ce_generator`, `freezed`, `drift_dev` dev tarafında. `background_downloader` dev_dependencies altında 9.5.9'a sabit.

## 2. CI işleri

Tetik özeti: `ci.yml` → PR (main/develop), push (yalnız main + `v*` tag), `workflow_dispatch` (girdi `build_apple`). `architecture.yml` → PR (develop/main), push main. Her iki dosyada `secrets.*` kullanımı **yok** (gizli bağımlılık yok); `permissions: contents: read`.

| İş | Ne koşar | Tetik / koşul | needs | Timeout | Tahmini süre | Kırılganlık |
|---|---|---|---|---|---|---|
| `analyze_test` (Analyze + Test) | disk boşaltma, flutter 3.47.5, Java 25, Android SDK paketleri, `pub get --enforce-lockfile` + `git diff --exit-code pubspec.lock`, `flutter analyze --fatal-warnings --no-fatal-infos`, `flutter test`, `flutter build apk --debug` | PR, main push, tag, dispatch | — | 60 dk | ~47-49 dk (son 3 başarılı koşu: 48,9 / 47,3 / 49,4 dk) | 60 dk sınırına 10 dk pay; golden'lar Linux'ta atlanır (macOS'ta üretilmiş; `LIFEOS_GOLDEN=1` zorlar); disk dolma geçmişi |
| `android_release_smoke` | imzasız `flutter build appbundle --release` (`LIFEOS_UNSIGNED_PREPARATION=1`), `tool/android_16kb_elf_check.py`, 500 MiB bütçe, AAB artifact | dispatch, main push, `v*` tag (PR'da yok) | analyze_test | 25 dk | ölçülmedi (PR'da koşmaz) | PR'da hiç koşmadığı için release kırığı main'e kadar görünmez |
| `macos_build` | `flutter build macos --release`, artifact | tag veya dispatch(`build_apple=true`) | — | 60 dk | ölçülmedi | macOS 10x dakika; test kapısından bağımsız |
| `ios_release_smoke` | `flutter build ios --release --no-codesign` | tag veya dispatch(`build_apple=true`) | analyze_test | 60 dk | ölçülmedi | Taze checkout'ta `ios/Runner.xcworkspace` yok (izlenmiyor) ve iş akışında `pod install` adımı yok; hibrit CocoaPods hattında iş büyük olasılıkla kırılır (doğrulanmadı) |
| `architecture-check` (architecture.yml) | ripgrep kurulumu, `tool/architecture_check.sh`, dürüstlük ve hukuk sayfası eşliği, katalog üretimi kontrolü | PR, main push | — | 3 dk | birkaç dk | `apt-get install ripgrep` aynasına bağımlı (LIFE-CI-01); ayna hatasında kapı kırmızı |

Güncel durum: CI GitHub faturalamasında bloklu (private repo); bu belgedeki tüm test kanıtı yerel koşudur, CI kanıtı değildir.

## 3. Build hattı

**iOS.** `enable-swift-package-manager: true` (LIFE-IOS-01, #254) ile hibrit: SwiftPM destekleyen eklentiler SwiftPM'den, desteklemeyenler (home_widget, printing, flutter_gemma statik xcframework ayarı) CocoaPods'tan; `ios/Podfile` + `Podfile.lock` izlenir, `Pods/` ve `Runner.xcworkspace` izlenmez. Mağaza yolu: `flutter build ipa --release --export-options-plist=ios/ExportOptions.plist` (yöntem `app-store`, otomatik imza) → altool yükleme. `scripts/build_store.sh` build/imza yapmaz: sağlayıcı rotasyon, ikili tarama, gizlilik eşliği ve bağımsız R2 makbuzlarının hash'lerini doğrulayan **kanıt kapısıdır**; kapı geçince "IMMUTABLE_ARTIFACT_SIGNING_REQUIRED" ile `exit 3` verir (kasıtlı). `ci_scripts/lifeos_ios_ci_build.sh` yerel arşiv/export betiği: mutlak `~/Documents/...` yoluna ve `.mcp.json` içinden ASC anahtar kimliği okumaya bağlı; taşınabilir değil.

**Android.** `compileSdk/targetSdk 37`, `minSdk 26` (Health Connect), NDK 30.0.16248370. `android/key.properties` yoksa ya da eksikse release imzası **kapanır**: Gradle açıkça hata verir (debug imzasına düşmez); yalnız `LIFEOS_UNSIGNED_PREPARATION=1` ile imzasız smoke paketi üretilir (mağazaya gönderilemez). `flutter build appbundle --release` → `tool/android_16kb_elf_check.py` (LOAD segment 16 KiB hizası) → 500 MiB bütçe.

**Makbuz akışı.** `yayin-makbuzu-ve-imza` yöntemi: temiz ağaçtan AAB/IPA, imza doğrulama, SHA-256, kaynak commit SHA'ya bağlı `RECEIPT.txt`; `tool/provider_release_receipt_check.py` ve `scripts/release_build_smoke.sh` ile birlikte çalışır. Bu görevde makbuz üretilmedi.

## 4. 20 kritik akış haritası

Durum tanımı: **çalışan** = ilgili test dosyaları yerel olarak koşturuldu ve geçti (cihaz/canlı kanıt ayrıca belirtilmedikçe YOK); **eksik** = kullanıcıya kapalı ya da kanıt boşluğu var; **kırık** = test düşüyor. Sayılar `flutter test` son satırı (`+geçen ~atlanan`).

| # | Akış | Test yolu (koşulan) | Durum | Kanıt |
|---|---|---|---|---|
| 1 | Onboarding + rıza | `test/features/onboarding` (10 dosya) | çalışan | +87, 0 hata |
| 2 | Giriş / kimlik | `test/features/auth` + `core/services/auth_*`, `unconfigured_auth_service_test` | çalışan (canlı Supabase kanıtı yok) | +60, 0 hata |
| 3 | Beyin kaydı (metin yakalama + onay) | `today/capture_submission_journey`, `capture_draft_retention`, `test/domain/capture` | çalışan | +171, 0 hata |
| 4 | Ses Z-Raporu | `test/features/z_raporu`, `brain/z_report_screen_test` | çalışan (gerçek mikrofon kanıtı yok) | +52, 0 hata |
| 5 | Finans girişi | `test/features/finance` (26 dosya) | çalışan | +637 ~56, 0 hata (56 atlanan testin nedeni incelenmedi) |
| 6 | Finans içe aktarma | `test/features/import` (8 dosya) | çalışan | +110, 0 hata |
| 7 | Sağlık izni + okuma (HealthKit/Health Connect) | `health/health_platform_permissions_test`, `test/platform` | çalışan (yalnız izin sözleşmesi; cihaz okuma kanıtı yok) | +26, 0 hata |
| 8 | Rutinler | `test/features/routines`, `core/services/routine_repository_test` | çalışan | +132, 0 hata |
| 9 | Programlar | `test/features/programs` (1 dosya) | çalışan (ince kanıt) | +4, 0 hata |
| 10 | Bugün | `test/features/today` (40 dosya) | çalışan; Ertele/Yok say için test yok | +269, 0 hata; `grep ertele/snooze/dismiss` test klasöründe 0 sonuç |
| 11 | Nehir (`ENABLE_NEHIR` kapalı) | `test/features/nehir` | çalışan (prototip, yayında kapalı) | +183, 0 hata |
| 12 | AI "Beyne sor" bulut gateway (`ENABLE_AI_GATEWAY`) | `core/ai_gateway_test`, `ai_gateway_consent_egress`, `cloud_ai_killswitch`, `ai_availability` | eksik (kullanıcıya kapalı; canlı gateway ve `integration_test/ai_gateway_native_test.dart` koşulmadı) | birim +53 geçti, 0 hata |
| 13 | Paywall / IAP | `test/features/paywall`, `subscription_lifecycle`, `subscription_restore_event`, `premium_catalog_contract` | çalışan (mağaza sandbox kanıtı yok) | +216, 0 hata |
| 14 | Hesap + veri silme | `account_deletion_service/safety/response_contract`, `privacy/complete_wipe_test` | çalışan | +47, 0 hata |
| 15 | Bulut senkron (`ENABLE_CLOUD_SYNC` kapalı) | `test/core/sync`, `security/sync_conflict_matrix_test` | çalışan (release'te kapalı) | +219, 0 hata |
| 16 | Yedek / dışa aktarma / geri yükleme | `backup_restore`, `export`, `core/storage/restore_corrupt_backup`, `backup_lifecycle`, `security/backup_account_lifecycle` | çalışan (cihaz kanıtı elle) | +121, 0 hata |
| 17 | Bildirimler | `notification_service_test`, `routine_notification_service_test`, `test/domain/notifications` | çalışan (platform bildirim teslimi kanıtsız) | +13, 0 hata |
| 18 | Yerelleştirme / dil | `test/core/localization` | çalışan (çeviri tamlığı ayrıca doğrulanmadı; Rusça ARB yok) | +39, 0 hata |
| 19 | Gizlilik/rıza ayarları + çökme raporlama rızası | `test/features/privacy`, `test/core/privacy`, `diagnostics_default_off_test` | çalışan | +152, 0 hata |
| 20 | Çevrimdışı Hive / şifreli Drift DB | `test/core/database`, `core/storage/hive_boot_storage_failure_test` | çalışan | +36 ~1, 0 hata |

Sayım: **çalışan 19 · eksik 1 · kırık 0.** Toplam koşulan: 2627 geçti, 57 atlandı, 0 düştü (bazı dosyalar akışlar arasında örtüşür, toplam benzersiz sayı değildir). Ek: `home_widget_service_test` +6 geçti (widget ayrı akış olarak sayılmadı).

Önemli sınırlar:
- `integration_test/` altındaki 7 dosya (`app_test`, `cross_domain_test`, `ai_gateway_native_test`, `manual_editor/records/restore_native_test`) cihaz/emülatör ister; bu görevde koşulmadı ve CI'da da koşmaz. Hiçbir akışın cihaz üstü uçtan uca kanıtı bu belgede yoktur.
- AUDIT §5 #19 (gerekçeli kart + Ertele/Yok say) ve #20 (hafıza sorgusu) "Eksik" demişti; `test/domain/memory` (engine, soru ayrıştırıcı) var ama koşturulmadı, bu yüzden hafıza sorgusu bu tabloda ayrı akış değildir.
- Golden testleri Linux'ta atlanır; macOS dışında görsel regresyon kanıtı sayılmaz.

## 5. Önerilen biletler (Backlog'a yazılmadı)

| Bilet | Öncelik | Cümle | Kabul |
|---|---|---|---|
| LIFE-CI-02 | P1 | `ios_release_smoke` işine `pod install` (veya `flutter build ios --config-only` + pod) adımı eklensin; taze checkout'ta `Runner.xcworkspace` oluşmalı. | `workflow_dispatch build_apple=true` koşusunda iş yeşil. |
| LIFE-QA-01 | P1 | Bugün kartı Ertele/Yok say için widget testi yazılsın. | `test/features/today` altında ertele ve yok say senaryoları, geçen test sayısı raporlanır. |
| LIFE-QA-02 | P1 | `integration_test/` dosyaları bir cihaz/emülatör koşusunda (elle ya da dispatch) çalıştırılıp sonuçları kaydedilsin. | 7 dosyanın geçen/düşen sayısı ve cihaz modeli belgelenir. |
| LIFE-DEP-01 | P1 | flutter_gemma ve flutter_gemma_litertlm (discontinued) için `flutter_edge_ai` geçiş değerlendirmesi. | Karar notu: geçiş maliyeti, iOS/Android derleme sonucu, model uyumu. |
| LIFE-DEP-02 | P2 | Minor/yama toplu güncelleme turu ve sentry_flutter 10 / SwiftPM etkisi. | Güncel `pub outdated` doğrudan paketlerde yalnız bilinçli major bırakır; analyze + test yeşil. |
| LIFE-CI-03 | P2 | `analyze_test` 47-49 dk ile 60 dk sınırına yakın; test bölme veya hızlandırma. | Ortalama süre ≤ 35 dk, sınır payı ≥ 20 dk. |
| LIFE-CI-04 | P2 | Android release smoke PR'da da (yol filtresiyle) koşsun ya da haftalık zamanlansın. | Gradle/NDK kırığı main öncesi yakalanır. |
| LIFE-BUILD-01 | P2 | `ci_scripts/lifeos_ios_ci_build.sh` mutlak yol ve `.mcp.json` kimlik okumasından arındırılsın. | Betik repo köküne göre çalışır, sır dosyası okumaz. |
| LIFE-QA-03 | P2 | Programlar akışı için test derinliği (şu an 1 dosya, 4 test). | Başlat/yeniden başlat/tamamla senaryoları kapsanır. |
| LIFE-QA-04 | P2 | `test/features/finance` içindeki 56 atlanan testin nedeni sınıflandırılsın. | Her atlama için gerekçe ya da yeniden açma. |
