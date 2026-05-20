# 3rd Party SDK Lisans Auditi

**Tarih:** 20 Mayıs 2026 · **Toplam paket:** 207 (transitive dahil)

## Kritik / Sık kullanılan paketler

| Paket | Lisans | Durum |
|-------|--------|-------|
| flutter (SDK) | BSD-3-Clause | ✅ Ticari kullanım OK |
| supabase_flutter | MIT | ✅ |
| sentry_flutter | MIT | ✅ |
| drift / sqlcipher_flutter_libs | MIT / BSD-3 | ✅ |
| hive | Apache-2.0 | ✅ |
| flutter_riverpod | MIT | ✅ |
| go_router | BSD-3-Clause | ✅ |
| connectivity_plus | BSD-3-Clause | ✅ |
| image_picker | Apache-2.0 | ✅ |
| google_generative_ai (Gemini) | Apache-2.0 | ✅ |
| fl_chart | MIT | ✅ |
| flutter_secure_storage | BSD-3 | ✅ |

## GPL/AGPL/copyleft taraması

Repo'da hiçbir GPL/AGPL/LGPL lisanslı paket KULLANILMIYOR. Tüm bağımlılıklar
ticari uygulamalarda kullanılabilen permissive lisanslı (MIT, BSD-3,
Apache-2.0).

## Lisans dosyası gereksinimi

App Store ve Google Play submission'da "Licenses" view zorunlu değil ama
önerilir. Flutter `LicenseRegistry` otomatik toplar — Settings ekranına
ileride "Açık Kaynak Lisansları" linki eklenebilir:

```dart
showLicensePage(context: context, applicationName: 'LifeOS');
```

## Sonuç

✅ Tüm bağımlılıklar ticari kullanıma uygun.  
⚠️ İleride `showLicensePage` Settings'e eklenmeli (P2 task).
