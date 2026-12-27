<!--
PR başlığı için Conventional Commits kullan:
  feat(scope):    yeni özellik
  fix(scope):     bug fix
  refactor(scope): davranış değiştirmeyen kod düzenlemesi
  perf(scope):    performans iyileştirmesi
  chore(scope):   build, CI, deps
  docs(scope):    sadece dokümantasyon
  test(scope):    sadece test
  style(scope):   formatlama
-->

## Özet

<!-- Bu PR ne yapıyor? 1-3 cümle. Why > What. -->

## Motivasyon / Bağlam

<!-- Bu değişiklik hangi sorunu çözüyor? Hangi issue'yu kapatıyor? -->

Closes #

## Değişiklikler

<!-- Maddeler halinde özet. -->

- 
- 
- 

## Test planı

<!-- Bu PR'ın doğru çalıştığını nasıl doğruladın? -->

- [ ] `flutter analyze --fatal-warnings --no-fatal-infos` → temiz
- [ ] `flutter test` → tüm yeşil
- [ ] Lokal smoke test: …
- [ ] (UI değişikliği varsa) ekran görüntüleri ekledim

## Mimari kontrolleri

- [ ] `lib/domain/` katmanı `data/`, `core/database/`, `drift`, veya `_impl` import etmiyor
- [ ] DI provider'ları sadece `lib/app/di/` altında oluşturuluyor
- [ ] Hassas veri (PII, sağlık metriği) plaintext loglanmıyor

## Store etkisi

- [ ] **Yok** — bu PR store metadata, izin, IAP, signing veya privacy'i etkilemiyor
- [ ] iOS Info.plist / Entitlements güncellendi
- [ ] AndroidManifest.xml / Gradle güncellendi
- [ ] Privacy manifest / Privacy policy etkilendi
- [ ] Yeni izin (kamera, mikrofon vb.) ekleniyor — açıklama eklendi mi?

## Ekran görüntüleri / Demo

<!-- (UI değişikliği varsa) öncesi/sonrası, GIF veya video. -->

## Notlar (optional)

<!-- Reviewer'ların dikkatini çekmesini istediğin yerler. -->
