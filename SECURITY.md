# Security Policy

LifeOS, kullanıcının **sağlık, finans, eğitim ve yaşam verilerini** taşıyan bir
uygulamadır. Güvenlik biz önceliğimizdir. Bir güvenlik açığı tespit ettiyseniz
**lütfen public issue açmayın** — bu rehberi takip edin.

## Desteklenen Sürümler

Sadece **en son major sürüm** güvenlik düzeltmeleri alır.

| Sürüm | Durum |
| --- | --- |
| Mağazadaki en yeni sürüm | ✅ Aktif destek |
| Daha eskisi | ❌ Güncelleme gerekir |

## Güvenlik Açığı Bildirme

### Tercih edilen yol — GitHub Security Advisories

[Yeni güvenlik bildirisi aç](https://github.com/kocakkmustafa/lifeos/security/advisories/new)

### Alternatif — E-posta

🔒 [kocakmkaan@gmail.com](mailto:kocakmkaan@gmail.com)

Konu satırına `[SECURITY] LifeOS` yazın.

### Raporda olması gerekenler

- Açığın türü (CWE kategorisi tercih edilir)
- Etkilenen kod yolu/fonksiyon
- Yeniden üretme adımları (PoC tercih edilir)
- Etki değerlendirmesi
- Çözüm önerin (varsa)

### Yanıt süresi

| Olay | Süre |
| --- | --- |
| İlk yanıt | ≤ 72 saat |
| Triage tamamı | ≤ 7 gün |
| Critical düzeltme | ≤ 30 gün |
| High düzeltme | ≤ 60 gün |
| Medium düzeltme | ≤ 90 gün |

## Güvenlik Mimarisi (özet)

LifeOS'un kullanıcı verilerini koruma katmanları:

| Katman | Mekanizma |
| --- | --- |
| **At rest (lokal DB)** | SQLCipher 4 — AES-256, PRAGMA key |
| **At rest (Hive boxes)** | AES-256 (encryption_key_manager.dart) |
| **At rest (secrets)** | flutter_secure_storage (iOS Keychain / Android Keystore) |
| **In transit** | HTTPS-only (NSAllowsArbitraryLoads=false, usesCleartextTraffic=false) |
| **Cloud (opsiyonel sync)** | Supabase RLS (Row-Level Security) tüm tablolarda |
| **Auth** | Email + password, JWT-based |
| **Telemetry** | Sentry (sendDefaultPii=false, beforeSend strips user) |

## Üçüncü taraf bağımlılıklar

`pubspec.yaml` paketleri Dependabot ile haftalık olarak izleniyor. CVE'li paket
tespit edilirse otomatik PR oluşturulur.

## Kapsam dışı

Aşağıdaki konular **bu güvenlik politikasının kapsamı dışındadır**:

- Üçüncü taraf hizmetlerin (Apple, Google, Supabase, Sentry, Gemini API) kendi güvenlik açıkları
- Kullanıcının kendi cihazının root/jailbreak edilmiş olması durumunda korumalar
- Sosyal mühendislik saldırıları (phishing, vb.)
- DoS / rate limiting (henüz public API yok)

## Coordinated Disclosure

Açık raporlandıktan sonra:

1. Triage + reproduce (≤ 7 gün)
2. Fix + private security PR (≤ 30 gün, severity'ye göre)
3. Yeni release + CVE assignment (yararlı durumlarda)
4. **30 gün sonra** public disclosure (raporlayan ile koordineli)

Raporlayanlara teşekkür notu CHANGELOG.md ve release notes'a (opt-in olarak) eklenir.

---

🛡️ **Sağ ol, daha güvenli bir LifeOS için.**
