# Test kanıtları

Bu dosya bölüm bölüm büyür; her bölüm kendi biletine aittir.

## LifeOS geri alma provası (QA-ALL-03a)

Tarih: 2026-11-14 · Kapsam: yalnız yerel; Netlify, mağaza, Supabase prod, etiket oluşturma/push yok.

### Önceki sürüm

- Son yayınlanmış mağaza sürümü: **1.6.1 (build 30)**; bir önceki: 1.6.0+19.
- Git'te `v1.6*` etiketi **yok** (`git tag --list 'v1.6*'` boş). Kural gereği en yakın pubspec sürüm commit'i kullanıldı: `2a8ce93c` "chore(release): LifeOS 1.6.1+30 store candidate" (2026-11-02; `version: 1.6.1+30` bu commit'te yazıldı, `main` pubspec geçmişindeki son sürüm değişikliği).
- Not: 1.6.1 ilk kez `14d20d07` ile (+20) girdi; 1.6.0+19 son görülen commit `34da53ab`.

### Yöntem

Detached worktree (`git worktree add --detach ../wt-rollback-prova 2a8ce93c`), yeni dal yok; birincil `app/` checkout'a dokunulmadı. Flutter 3.47.5 (stable).

### Sonuç tablosu

| Adım | Komut | Süre (sn) | Çıkış | Not |
|---|---|---|---|---|
| Worktree | `git worktree add --detach ../wt-rollback-prova 2a8ce93c` | ~5 | 0 | 1592 dosya |
| Bağımlılık | `flutter pub get --enforce-lockfile` | 11 | 0 | yalnız ICU/arb uyarıları (pl) |
| Pod | `cd ios && pod install` | 32 | 0 | build-settings uyarıları, hata yok |
| Derleme | `flutter build ios --simulator --debug --no-codesign` | 183 | 0 | Xcode 159,1 sn; `home_widget` ve `printing` SwiftPM desteklemiyor uyarısı (ileride hata olacak) |
| Sürüm doğrulama | `plutil -p build/ios/iphonesimulator/Runner.app/Info.plist` | <1 | 0 | `CFBundleShortVersionString` = 1.6.1, `CFBundleVersion` = 30 |

Eski sürüm bu makinede (güncel Flutter, SwiftPM geçişi sonrası) sorunsuz derlendi; engel yok. Derlenen .app `YULA iPhone` simülatörüne **kurulmadı** (kurulu develop sürümü ve veri korunsun diye); sürüm yalnız Info.plist'ten doğrulandı.

### Geri-ileri provası (develop'u yeniden kurma)

Ayrı prova: `holding/bin/sim-yukle.sh lifeos --platform ios` develop'u (`a21c8a5c`) `YULA iPhone`a yeniden kurdu. Süre 241 sn, çıkış 0, `ios=ok android=skip`, `TAMAM` (Xcode 122,8 sn). Bu, "önceki sürüme git, sonra güncel develop'a dön" döngüsünün ileri yönüdür; geri yön (eski .app'i cihaza kurma) veri riski nedeniyle yapılmadı.

### Geri alma stratejileri (kısa)

1. Mağazada önceki sürümü yeniden yayınlama: App Store'da önceki onaylı sürüm/build'i yeniden gönderme (build numarası geriye gitmez; düzeltme için daha yüksek build gerekir), Play'de önceki AAB'yi yeni sürüm koduyla yayma. Kurucu onayı ister.
2. `main`'den revert PR: sorunlu merge'i `git revert -m 1 <merge>` ile geri alan normal PR, CI yeşil sonrası normal merge; force push yok.
3. Yerel doğrulama (bu bölüm): geri alınacak sürümün temiz worktree'de derlenebildiği kanıtlandı (toplam ~226 sn: pub get + pod + build).
