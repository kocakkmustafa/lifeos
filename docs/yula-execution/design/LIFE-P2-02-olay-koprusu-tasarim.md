# LIFE-P2-02 — İzinli ürünler arası minimal olay köprüsü: kapsam ve tasarım notu

Durum: öneri (kod yok). Tarih: 2026-11-14. Bağımlılık: CORE (ADR madde 4, `CORE-P1-02`). Kaynaklar (vault `40 Referanslar/`): CORE-P0-01 (consent, egress, revocation, ADR), CORE-P1-02 (olay sözleşmesi v1, 16 test), SEC-P0-01 (§1.1 LifeOS egress, §3.1 L1-L8). Bulunamayan bilgi "belirsiz" yazıldı.

## 0. Repoda bugün olan (kanıt)
- Olay köprüsü, `PermittedEvent` ya da çapraz-ürün olay yapısı **yok**. `integration_test/cross_domain_test.dart` yalnız `/insights/cross-domain` rota gezinmesini sınar (alan-arası = LifeOS içi korelasyon, ürünler arası değil).
- Rıza örneği: `lib/core/services/ai_gateway.dart` (`consentVersion 'ai-text-v2'`, yoksa `consent_required`). Sürümlü, geri alınabilir genel rıza deposu belirsiz; "rıza geri çekme" akışı CORE-P0-01'e göre UNKNOWN.
- Depolama: Drift + SQLCipher, Hive (`lib/core/security/encrypted_box_opener.dart`). Egress kapıları: `lib/core/config/runtime_flags.dart`, `sentry_privacy_gate.dart`.
- App Group `group.com.mustafakaankocak.lifeos` yalnız LifeOSWidget için (`ios/Runner/Runner.entitlements`); entitlement yorumu: grup App ID'ye atanmazsa ASC ingestion sessiz reddi. Başka ürünle paylaşım için Ostinato tarafı ve provisioning durumu belirsiz.

## 1. Köprü neyi gönderir/alır
Çerçeve: CORE-P1-02 v1 sözleşmesi aynen (tek yön ürün → LifeOS; LifeOS çıkış olayı **yok**). İlk sürümde LifeOS yalnız **alıcıdır**.

| Alan | Öneri |
|---|---|
| Olay türü (v1) | `practice.completed` (Ostinato → LifeOS, "bugün N dk pratik"). Tek tür; bilinmeyen tür reddedilir |
| Gövde | `duration_seconds` (1–14400); isteğe bağlı `instrument_category` (yalnız scope'ta varsa) |
| Zarf | `event_id`, `version`, `origin_app`, `target_app`, `kind`, `user_subject_id` (pairwise), `consent_id`, `purpose`, `scope`, `issued_at`, `expires_at` (≤15 dk), `idempotency_key`; alıcı `delete_at` (varsayılan 30 gün) |
| ASLA çıkmaz/girmez | Ham ses/kayıt, sağlık verisi (HealthKit/kalp atışı), duygu/ruh hali, finans, günlük/not metni, e-posta/ad/telefon, cihaz kimliği, konum, serbest metin. LifeOS'tan hiçbir kayıt dışarı çıkmaz (v1) |
| Ürünler | Ostinato: tek aday (CORE-P1-02 akışı). Braavolabs ve Motion: **belirsiz**, backlog/kaynakta LifeOS olay akışı tanımı yok; v1 kapsamı dışı |

## 2. Kanal seçenekleri (dış etki = kurucu kararı)
| Kanal | Artı | Eksi |
|---|---|---|
| a) Yerel: App Group paylaşımlı kutu | Ağsız, egress yok | Ostinato ile ortak grup + provisioning; geçmişte entitlement kazası (yukarıda); iOS/Android eşitsiz (Android karşılığı belirsiz) |
| b) Yerel: deep link / pasteboard | Entitlement gerektirmez | Pasteboard sızıntı yüzeyi (başka uygulama okur); deep link imzasız, boyut/aldatma riski; önermem |
| c) Supabase | Çok-cihaz, ürünler bağımsız | Gerçek egress, RLS/şema = prod işi, gizlilik metni etkisi; `CORE-P2-01` (pairwise kimlik, egress makbuzu, hukuk) öncesi yapılmaz |
**Öneri:** v1'de kanal **seçme**; önce kanaldan bağımsız yerel çekirdek (§4). Üretim kanalı için (a) tercih adayıdır; (c) yalnız kurucu onayı ve P2 sonrası.

## 3. Rıza + revocation akışı (CORE-P1-02 ile uyum)
- Rıza alıcı tarafta saklanır: {origin, target, purpose, scope, version, `granted_at`, `expires_at` (90 gün), durum}; çiftli ve amaca bağlı. Başka üründeki rıza geçerli sayılmaz (CORE-P0-01 "Yasak"). OS izni ≠ rıza.
- Alıcı kapısı sırası (T01-T16'ya birebir): şema → consent (çift, amaç, scope, durum, süre) → replay (`event_id`) → saat kayması → minimizasyon → kabul/ret (`reason_code`, PII yok).
- Revocation: `revoke(consent_id)` yeni olayı hemen durdurur (önbellek yok ya da ≤1 sn), kuyruktaki olayları siler, kabul edilmişleri `purge_delivered` ile siler (kurucu kararı 2026-11-08 "Evet, sil"); tombstone yalnız `consent_id`+`revoked_at`. Yeniden verme = yeni `consent_id`. Yasal saklama istisnası: kullanıcıya dürüstçe "tutuldu" (hukuk görüşü P2).
- Uyum: LifeOS testleri CORE-P1-02 sandbox'ının (Python, `scratch/2026-11-08-core-p1-02-poc/`) vaka kimlikleri ve ret kodlarını kullanır; sözleşme tek kaynak, LifeOS Dart'ta kendi tipini yazar (PoC §6 "sözleşme doğrulanırsa ürünler kendi tipleriyle uygular").

## 4. Ağsız, yalnız-yerel ilk adım — önerilen alt biletler
Kural: ağ, Supabase, mağaza, başka ürün yok; hepsi `develop` PR + birim test; kullanıcı arayüzüne görünür değişiklik yok (bayrak kapalı).

**LIFE-P2-02a — Olay şeması + doğrulayıcı.** Dart tipi `PermittedEvent` (v1) ve saf doğrulayıcı (şema, TTL, sürüm, bilinmeyen/yasak alan). Kabul: T03, T07, T13, T12 benzeri vakalar yeşil; yasak alan listesi (`audio_b64`, `heart_rate`, `mood`, `email`) ret; çıktı/logda değer yok; `flutter analyze` + test sayısı raporlanır.

**LIFE-P2-02b — Rıza kapısı + revocation (yerel depo).** Şifreli yerel consent deposu, `grant/revoke/expire`, kapı sırası §3, `purge_delivered` ve tombstone. Kabul: T01, T02, T04, T05, T09, T10, T15 eşdeğerleri yeşil; revoke sonrası ilk ret süresi ölçülür (süreç içi, SLA iddiası yok); AI gateway rızasıyla ayrı anahtar (karışmaz).

**LIFE-P2-02c — Yerel olay günlüğü + sızıntı ve uyum testi.** Kabul edilen olayların minimize saklanması (`delete_at` temizliği), Sentry/log kapısında olay alanı yok (SEC L8 benzeri), ağ çağrısı 0 testi (kapı kodunda HTTP yok, kaynak incelemesi + birim), CORE-P1-02 sandbox fixture'ları (seed=20261108) JSON olarak içe alınıp aynı sonuç özeti. Kabul: T06, T08 (LifeOS tarafı yalnız alıcı kimliği), T14, T16 eşdeğerleri; kanarya 0.
Sıra: a → b → c. Kanal, UI ve gerçek ürün yok; bunlar kurucu kararına bağlı (§5).

## 5. Kurucu kararı gerektirenler
1. **Kanal:** App Group / deep link / Supabase (§2). Öneri: şimdi seçme; a→c ile çekirdeği yap. App Group seçilirse Ostinato provisioning ve entitlement dump doğrulaması ayrıca onay ister.
2. **Hangi ürünler:** yalnız Ostinato mu (öneri), Braavolabs/Motion eklensin mi (belirsiz, ayrı sözleşme gerekir).
3. **Hangi olaylar:** yalnız `practice.completed` (öneri); LifeOS → ürün yönü ve diğer türler (ör. Motion ders tamamlama) v2.
4. **Gizlilik metni:** köprü açıldığında LifeOS gizlilik metni, App Store gizlilik beyanı ve Play Data Safety güncellenir (alıcı verisi, saklama 30 gün, silme). Metin değişikliği ve mağaza beyanı kurucu/mağaza onayıdır; v1 (bayrak kapalı, kullanıcıya görünmez) metni değiştirmez.
5. **Saklama/rıza süreleri:** 30 gün saklama, 90 gün rıza, 15 dk TTL varsayılanları onaylansın.
6. **Hukuk:** yasal saklama istisnası ve çocuk (13 yaş altı, Ostinato) akışı `CORE-P2-01` kapsamında; çözülmeden gerçek kullanıcıya açılmaz.
