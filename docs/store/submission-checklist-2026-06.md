# LifeOS — Store Submission Checklist (2026-06)

Kod tarafı bu repo'da kapatıldı (branch `chore/store-redproof-faz0`). Aşağıdakiler **konsol aksiyonları** — submit öncesi sırayla işaretle.

## A. App Store Connect (iOS)

### A1. Yaş derecelendirme anketi 🔴 (deadline 31 Oca 2026 GEÇTİ)
- ASC → App → App Information → **Age Rating** → yeni anketi yanıtla.
- Kritik sorular: **"Medical or wellness topics"** → Evet (sağlık takibi); **AI chatbot/asistan** → "AI üretimi içerik var, hassas içerik üretimi filtreli/sınırlı" (brain Q&A + öneriler). Muhtemel sonuç **13+ / 16+** — kabul et, düşürmeye çalışma.
- Yanıtlanmadan yeni build SUBMIT EDİLEMEZ.

### A2. IAP'leri version'a bağla 🔴 (geçmiş reddin kök nedeni)
- Version sayfası → **In-App Purchases and Subscriptions** bölümü → Plus + Pro aboneliklerini **UI'dan seç** (API-only submit bağlamıyor).
- İlk abonelik submit'i version ile birlikte gider; IAP'ler "Ready to Submit" durumunda olmalı.

### A3. Export compliance 🟡 (plist artık `true`)
- Yeni build yüklenince ASC sorar: **"Does your app use encryption?" → YES** → **"standard encryption algorithms"** (SQLCipher/AES-256, Hive AES) → proprietary değil.
- **Fransa:** ya ANSSI beyanını ASC'den yükle ya da ilk sürümde Fransa'yı territory listesinden çıkar (önerilen: çıkar, sonra ekle).
- ABD self-classification report: yıllık e-posta (crypt@bis.doc.gov + enc@nsa.gov) — takvime not.

### A4. Review Notes + metadata 🔴
- `review-notes-template.md` içeriğini Review Notes alanına yapıştır (login'siz tam kullanım + IAP yolu + AI opsiyonel model indirme).
- Privacy Policy URL: `https://lifeos-legal.vercel.app/privacy` · Terms (EULA): description sonuna link veya custom EULA alanı.
- Privacy Nutrition Label ↔ `data-safety-matrix.md` ile senkron.

### A5. DSA trader status (EU'da yayın için) 🟡
- ASC → Business → trader bilgilerini doğrula (adres+telefon+e-posta **EU store'da herkese görünür** — sanal ofis düşün). EU territory'leri ancak doğrulama sonrası açılır.

## B. Google Play Console

### B1. Listing ilk paragraf disclaimer'ı 🔴 (Oca 2026 health enforcement)
- 10 dilde mağaza açıklamasının **İLK paragrafına** `play-listing-medical-disclaimer.md` metnini koy. Eksik dil = update reddi riski.

### B2. Health Connect izin gerekçeleri 🔴
- Console → App content → Health apps declaration: yalnızca manifest'te kalan veri tipleri; her tip için "kullanıcıya görünen özellik" cümlesi (`data-safety-matrix.md` §3).
- Health Connect privacy policy linki = listing'deki linkle AYNI olmalı.

### B3. Data safety formu 🔴
- `data-safety-matrix.md` §1-2'yi forma birebir geçir. **Account deletion URL:** `https://lifeos-legal.vercel.app/delete-account` (legal site redeploy edilmeli!).

### B4. Kapalı test → üretim 🟡
- 12 tester / 14 gün KESİNTİSİZ (15 tester buffer doğru). "Apply for production" formunda: spesifik tester feedback örnekleri + yapılan değişiklikler (PR geçmişinden 3-4 somut örnek), yıl-1 kurulum tahmini, hazır-olma gerekçesi. Tek cümlelik cevaplar red yiyor.

### B5. Declaration'lar 🟡
- Foreground service: **kullanmıyoruz** → "no" işaretle; manifest'te FGS izni olmadığını doğrula.
- Photo/Video policy: READ_MEDIA_IMAGES kaldırıldı (v15) ✓ — formda "system picker kullanıyoruz" de.

## C. Build-zamanı doğrulamalar (her release)
- [ ] `flutter analyze` temiz + test suite yeşil
- [ ] `--dart-define` listesinde `ENABLE_CLOUD_AI` YOK (default false kalsın)
- [ ] Android 14+ gerçek cihazda: rutin hatırlatıcısı zamanında geliyor mu (merged manifest: `aapt dump permissions app-release.apk | grep -i alarm` → USE_EXACT_ALARM OLMAMALI)
- [ ] iOS build sonrası ASC mail: ITMS-91053 (privacy manifest) uyarısı var mı → plugin güncelle
- [ ] Binary string taraması: `strings app.aab | grep hf_` → HuggingFace token sızıntısı yok (dart-define gömülüyor — beklenen; gated model kullanılmıyorsa boş geç)
