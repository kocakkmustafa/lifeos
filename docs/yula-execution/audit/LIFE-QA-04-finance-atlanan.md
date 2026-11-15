# LIFE-QA-04 — finance atlanan testlerin sınıflandırması

Tarih: 2026-11-14 · Kapsam: `test/features/finance` · Taban: `origin/develop` a21c8a5c

## Bulgu
Koşuda "~56" atlama; kaynakta tek atlama mekanizması var. `_fileSqliteEnabled` bayrağı (`bool.fromEnvironment('LIFEOS_FINANCE_FILE_SQLITE')`) kapalıyken `skip: !_fileSqliteEnabled` 56 testi atlıyor. Döngü: 14 yerel ayar x 4 tür (budget, goal, asset, subscription) = 56. Diğer eşleşmeler (`recurring_service_test.dart:64,91` `svc.skip(...)`) servis çağrısıdır, test atlaması değildir.

## Tablo
| Dosya:satır | Test | Mekanizma | Sınıf | Gerekçe / sonuç |
|---|---|---|---|---|
| finance_planning_forms_locale_test.dart:350 (satır eklemesi sonrası ~357) | `<tür> <yerel ayar> real form survives file SQLite close/reopen` (56 örnek) | `skip: !_fileSqliteEnabled` (dart-define opt-in) | A | Gerekçe kodda yoktu; eklendi. Test makineye bağlı mutlak `_ownedReportRoot` altında rapor-sahipli TMPDIR ister ve diske gerçek şifresiz SQLite yazar; CI/başka makinede koşamaz. Opt-in koşu (TMPDIR=<root>/tmp-qa04, `--dart-define=LIFEOS_FINANCE_FILE_SQLITE=true`): 338 geçti, 0 düştü, 2 ardışık koşuda kararlı. Varsayılan açılamaz (yol sabit), bu yüzden kalıcı atlama. |

Not: `git log -S` yalnız ilk ekleyen commit 4c320e28 ("preserve sync history and locale finance input") gösterdi; atlama baştan opt-in tasarımıdır.

## Özet
- Toplam atlama: 56 · A: 56 · B: 0 · C: 0
- Yeniden açılan: 0 (opt-in koşuda 56/56 geçiyor; varsayılan açma, sabit makine yolu nedeniyle CI'yi kırar)
- ENGEL: 0
- Öncesi: +637 geçti, ~56 atlandı · Sonrası: değişmedi (yalnız yorum eklendi)
- Öneri (kapsam dışı): `_ownedReportRoot` yerine `Directory.systemTemp` kullanılırsa test açılabilir; ayrı iş.

## LIFE-QA-07 sonucu

`finance_planning_forms_locale_test.dart` kurulumu `_ownedReportRoot`/TMPDIR bağımlılığından `Directory.systemTemp.createTempSync('lifeos_finance_')` + `finally` içinde `deleteSync(recursive: true)` kullanımına taşındı; `skip: !_fileSqliteEnabled` ve `LIFEOS_FINANCE_FILE_SQLITE` bayrağı kaldırıldı. Üretim (`lib/`) diff'i 0.

- Önce: `flutter test test/features/finance` +637 ~56 (56 atlama).
- Sonra: +693 ~0 (56 test varsayılan koşuda geçti); dosya tek başına 3 ardışık koşuda 338/338, ~25-35 sn.
- Temizlik: koşu sonrası `$TMPDIR` içinde `lifeos_finance*` kalıntısı 0.
