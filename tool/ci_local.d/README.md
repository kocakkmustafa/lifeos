# tool/ci_local.d — yerel CI kanca noktası

`tool/ci_local.sh` kapılardan sonra, ağır adımlardan (tam test, APK, AAB) önce bu dizindeki `*.sh` dosyalarını ada göre sırayla koşar.

- Ortam: `CI_LOCAL_ROOT` (depo kökü), `CI_LOCAL_OUT` (kayıt dizini; ek çıktı buraya yazılabilir).
- Sıfır dışı çıkış kodu = `hooks` adımı düşer, yerel CI `FAIL` olur.
- Betik yalnız okuma yapmalı; depoyu değiştirmemeli, ağ kullanmamalı.
- **LIFE-090a (Y4/Y5/Y11 otomatik denetimi)** için ayrılmış yerdir: kural denetimi `tool/ci_local.d/90-y-kurallari.sh` olarak eklenir. Aynı betik CI'a `architecture.yml` içinden de bağlanabilir.
- Kanca yoksa adım "kanca yok" yazıp geçer.
- `10-tool-tests.sh`: kapının kendi araç testleri (yalnız geçici dizine yazar).

## CI eşliği haritası (L2-020)

`tool/tests/test_ci_parity.py` aşağıdaki üç tabloyu okur; iş akışı, test dosyası ya da atlanan vaka değişip tablo değişmezse düşer.

### İş haritası

| Uzak iş | Yerel adım | Fark |
|---|---|---|
| `ci.yml:analyze` | `pubget` `analyze` | Aynı komutlar (`rust/` pub get aynı betik). |
| `ci.yml:test` | `test` | Uzak: 8 parça (zorunlu adlı altı + `extra part`, `extra part 2`), dosya başına, ölçülen süreye göre (`tool/split_tests.py`). Yerel: tek koşu, iki aşama (`nested-flutter` ayrı). Parça kapsam özeti yalnız rapordur. |
| `ci.yml:coverage` | `test` `diff_cov` | Aynı betik ve eşik (%80). "Parça birleşimi tam mı" adımı yalnız parçalı koşuya özgüdür. Yerel kapsama macOS golden'larını da içerir. |
| `ci.yml:goldens` | `test` | Yerel `test` macOS'ta golden'ları da koşar; macOS dışında atlanır. Uzak atlamayı yasaklar, yerel saymaz. |
| `ci.yml:apk_smoke` | `apk_smoke` | Aynı komut ve aynı kitaplık denetimi (`tool/android_components.sh`); uzakta ayrıca telefon uygulamasının Kotlin birim testleri (`:app:testDebugUnitTest`, L2-198) ve Wear OS modülü (`-Plifeos.wear=1 :wear:assembleDebug :wear:testDebugUnitTest`, L2-165), yerelde yok; yerelde disk temizliği ve SDK kurulumu yok. Uzakta Gradle bağımlılık önbelleği var (yalnız main yazar; `android_release_smoke` ve `android-smoke.yml` de okur). |
| `ci.yml:watch_ios` | YOK | L2-165: saat uygulaması (watchOS) imzasız derlemesi ve kutu testleri (düz Swift). Yerel kapıda karşılığı yok; elle: işteki iki komut (yalnız macOS). |
| `ci.yml:analyze_test` | `analyze` `test` `apk_smoke` `diff_cov` | Kapı işi (`Analyze + Test`); yereldeki karşılığı makbuz sonucudur. |
| `ci.yml:android_release_smoke` | `aab_release` `elf_16kib` | Yalnız `--main` profili. Uzakta PR'da atlanır; main push, `v*` etiketi, elle koşu ve gece turunda çalışır. |
| `ci.yml:macos_build` | YOK | Yerel kapıda karşılığı yok. Yalnız `v*` etiketi, elle koşu (`build_apple`) ya da gece turu ile çalışır. |
| `ci.yml:ios_release_smoke` | YOK | Yerel kapıda karşılığı yok; elle: `BUILD_IOS=1 scripts/release_build_smoke.sh` (sabit Flutter yolu ister). Uzakta `v*` etiketi, elle koşu ya da gece turu. |
| `android-smoke.yml:android_smoke` | `aab_release` `elf_16kib` | Yalnız `--main`. Uzakta Android yollarına dokunan PR'da, pazartesileri ve elle. |
| `architecture.yml:architecture-check` | `gates` `hooks` | Aynı betikler. |
| `architecture.yml:edge-functions` | `deno` | Aynı betik; yerelde deno yoksa UNRUN. |
| `gate-extras.yml:sql` | `sql` `hooks` | Uzak yığını kendi başlatır; yerelde stack yoksa UNRUN. Kalıp testi yerelde `hooks` içinde. |
| `gate-extras.yml:rust` | `rust` `hooks` | Aynı betik (`rust/gates.sh`); sözleşme testi yerelde `hooks` içinde. |
| `gate-extras.yml:secrets` | `secrets` | Aynı betik. |
| `gate-extras.yml:osv` | `osv` | Aynı betik; yerelde araç ya da ağ yoksa UNRUN. |
| `gate-extras.yml:license` | `license` `pubget` | Aynı betik; `rust/` pub get yerelde `pubget` adımındadır. |
| `android-screen-tests.yml:android-screen-tests` | YOK | L2-156: Android emülatöründe uygulamanın ekran testi (`integration_test/android_device_trial.py`). Emülatör ister; yerel kapıda karşılığı yok. Zorunlu denetim değil; kapsadığı dosyalar değişince ve gece saatle koşar. |
| `android-update-screen-tests.yml:android-update-screen-tests` | YOK | L2-018, L2-051: Android emülatöründe kurulu 1.6.1 üstüne güncelleme, iki hesap ve misafirle, Docker'sız yerel stack ile (`integration_test/android_update_trial.py`). Emülatör ister; yerel kapıda karşılığı yok. Zorunlu denetim değil; kapsadığı dosyalar değişince ve gece saatle koşar. |
| `android-language-walk.yml:android-language-walk` | YOK | L2-194, L2-195: Android emülatöründe ana ekranların her dilde, en büyük yazı boyutuyla ekran testi (`integration_test/android_language_walk.py`). Emülatör ister; yerel kapıda karşılığı yok. Zorunlu denetim değil; yalnız kapsadığı dosyalar değişince koşar. |
| `ios-screen-tests.yml:ios-screen-tests` | YOK | L2-026: iPhone simülatöründe RunnerTests ve ekran testi (`integration_test/ios_device_trial.py`). macOS ve simülatör ister; yerel kapıda karşılığı yok. Zorunlu denetim değil; yalnız kapsadığı dosyalar değişince ve gece saatle koşar. |
| `ios-screen-tests.yml:ios-crash-report` | YOK | L2-198: iPhone simülatöründe gerçek bir çökmeden sonra raporun içeriği (`integration_test/ios_crash_trial.py`). macOS ve simülatör ister. Zorunlu denetim değil. |
| `ios-screen-tests.yml:ios-record-search` | YOK | L2-093: iPhone simülatöründe kayıt aramasının ekran testi (`integration_test/ios_record_search_trial.py`). macOS ve simülatör ister. Zorunlu denetim değil. |
| `ios-screen-tests.yml:ios-two-phones` | YOK | L2-150: aynı anda iki iPhone simülatöründe eşleştirme ve kurtarma kodu, Docker'sız yerel stack ile; giden isteklerde ve günlüklerde açık içerik aranır (`integration_test/ios_two_phones_trial.py`). macOS ve simülatör ister. Zorunlu denetim değil. |
| `android-history-screen-test.yml:android-history-screen-test` | YOK | L2-080: Android emülatöründe kayıt geçmişinin ekran testi, misafir ve yerel stack'teki uydurma hesapla (`integration_test/android_history_trial.py`). Emülatör ister; yerel kapıda karşılığı yok. Zorunlu denetim değil; yalnız kapsadığı dosyalar değişince koşar. |
| `harici:Supabase Preview` | YOK | Supabase GitHub uygulamasının denetimi; iş akışı bu depoda değil, ne zaman koştuğu buradan doğrulanamaz. En yakın yerel kanıt `sql` adımıdır (çalışan yerel stack ister). |

Yalnız yerelde olan: `arch_test` (`test/architecture_test.dart` erken koşusu).

### Bir kez koşmayan test dosyaları

Tabloda olmayan her test dosyası uzakta 1, yerelde 1 kez koşmalıdır.

| Dosya | Uzak | Yerel | Neden |
|---|---|---|---|
| `test/architecture_test.dart` | 1 | 2 | Bilinçli tekrar: `arch_test` erken düşer, `test` adımı da koşar. |
| `rust/test/*_test.dart` | 0 | 0 | AÇIK: hiçbir iş `dart test` çağırmıyor; testler macOS kitaplık yolunu (`.dylib`) bekliyor. |
| `integration_test/device_trial_android_test.dart` | 0 | 0 | `flutter test` ile değil, `android-screen-tests` işinde uygulamanın giriş noktası olarak derlenip koşar. |
| `integration_test/history_trial_android_test.dart` | 0 | 0 | `flutter test` ile değil, `android-history-screen-test` işinde uygulamanın giriş noktası olarak derlenip koşar. |
| `integration_test/app_update_test.dart` | 0 | 0 | `flutter test` ile değil, `android-update-screen-tests` işinde uygulamanın giriş noktası olarak derlenip koşar. |
| `integration_test/device_trial_test.dart` | 0 | 0 | `flutter test` ile değil, `ios-screen-tests` işinde uygulamanın giriş noktası olarak derlenip koşar. |
| `integration_test/crash_report_trial_test.dart` | 0 | 0 | `ios-screen-tests` işinde `ios_crash_trial.py` derleyip koşar. |
| `integration_test/record_search_trial_test.dart` | 0 | 0 | `ios-screen-tests` işinde `ios_record_search_trial.py` derleyip koşar. |
| `integration_test/two_phones_test.dart` | 0 | 0 | `ios-screen-tests` işinde `ios_two_phones_trial.py` derleyip koşar. |
| `integration_test/language_walk_android_test.dart` | 0 | 0 | `flutter test` ile değil, `android-language-walk` işinde uygulamanın giriş noktası olarak derlenip koşar. |
| `integration_test/*_test.dart` | 0 | 0 | Cihaz ya da simülatör ister; elle koşulur. |
| `tool/test_ai_gateway_sql.py` | 0 | 0 | Elle: tek kullanımlık PostgreSQL (`--pg-bin`, `--migration`) ister. |
| `supabase/drafts/*_contract.sql` | 0 | 0 | Taslak; uygulanmamış göçün sözleşmesi. |
| `ios/RunnerTests/RunnerTests.swift` | 1 | 0 | `ios-screen-tests` işi koşar; simülatör ister. |
| `macos/RunnerTests/RunnerTests.swift` | 1 | 0 | Boş Xcode şablonu; hiçbir iş koşmaz. Sayaç `xcodebuild test` satırlarını sayar, iOS adımı burada da görünür. |

### Koşulla atlanan vakalar

| Dosya | Ne zaman atlanır |
|---|---|
| `test/goldens/degisimler_golden_test.dart` | macOS dışında (uzakta `goldens` işi koşar). |
| `test/goldens/confirm_strip_golden_test.dart` | macOS dışında (uzakta `goldens` işi koşar). |
| `test/goldens/legacy_backup_banner_golden_test.dart` | macOS dışında (uzakta `goldens` işi koşar). |
| `test/core/database/encryption_test.dart` | Bir vaka macOS'ta: yalnız uzakta koşar, yerelde hiç. |
| `supabase/functions/ai-gateway/secret_key_local_test.ts` | Yerel stack anahtarları verilmeden: kapıda uzakta da yerelde de atlanır. |
| `supabase/functions/delete-account/supabase_secret_key_local_test.ts` | Aynı. |
| `supabase/functions/google-rtdn/restore_local_test.ts` | Aynı. |
| `supabase/functions/google-rtdn/subscription_write_local_test.ts` | Aynı. |
| `supabase/functions/mcp/refusals_local_test.ts` | Geçici veritabanı verilmeden: dizin koşusunda atlanır. `tool/edge_functions_check.sh` içindeki `supabase/local/mcp_refusals.py` adımı veritabanını kurar ve onu uzakta da yerelde de koşar. |
