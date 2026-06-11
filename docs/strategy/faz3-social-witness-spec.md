# Faz 3.2 — Sosyal "Witness" Mini-Spec (taslak, ürün kararı bekler)

**İlke (kanıt-temelli):** Habitica'nın ceza-ortaklığı modeli akademik çalışmada 45/45 katılımcıda negatif etki üretti; Finch'in baskısız modeli ($30-40M ARR) kazandı. LifeOS sosyali **tanıklık + cesaretlendirme** olarak kurar: feed yok, leaderboard yok, rekabet yok, ceza yok.

## v1 Kapsamı ("Witness")
- **Davet:** tek kullanımlık kod/link ile 1-5 "tanık" (arkadaş/partner/koç). Public profil YOK.
- **Paylaşılan şey (opt-in, granüler):** SADECE seçilen rutinlerin tamamlanma durumu (✓/—) + streak. Sağlık değerleri, finans, journal ASLA paylaşılmaz.
- **Etkileşim:** tanık tek dokunuşla "yanındayım" (3-5 hazır nazik tepki; serbest mesaj v1'de YOK → moderasyon yükü sıfır).
- **Goal Buddy (v1.5):** iki kullanıcı aynı hedefe bağlanır; ikisi de tamamlayınca ortak kutlama (Forest "Plant Together" opsiyonel-ortak-an modeli; başarısızlıkta ceza YOK).

## Mimari Eskizi
- Supabase: `witness_links` (owner_id, witness_id, status), `shared_routines` (link_id, routine_id, share_streak bool), `witness_reactions` (link_id, date, reaction enum). RLS: yalnız link tarafları okur. Tamamlanma push'u: mevcut sync altyapısı üzerinden yalnız OPT-IN rutinler için minimal satır (routine adı bile opsiyonel — "Rutin 1" takma adı seçeneği).
- Push bildirim: tanık tepkisi → owner'a (mevcut bildirim altyapısı).

## KARARLAR (2026-06-11, kurucu onayı)
1. **Hesap ZORUNLU:** Witness özellikleri yalnız hesaplı kullanıcıya açılır. Uygulamanın geri kalanı hesapsız çalışmaya devam eder; witness akışına giren kullanıcı önce hesap oluşturur ("Tanık eklemek senkron hesabı gerektirir" ekranı). Tier: v1'de TÜM hesaplı kullanıcılara açık (free dahil — sosyal ağ etkisi kilitlenmez; premium'a derinlik düşer: >2 tanık Plus).
2. **Rutin adı paylaşımı DEFAULT AÇIK;** rutin başına "takma adla paylaş" opsiyonu kalır (davet ekranında tek satır bilgi: "Tanıkların rutin adlarını görür — istersen ada takma ad ver").

## KVKK/GDPR Tasarımı (karar: aşağıdaki çerçeve uygulanacak)
- **Hukuki dayanak:** Açık rıza (KVKK m.5/1, GDPR Art. 6(1)(a)). Rıza, davet OLUŞTURURKEN ve davet KABUL EDERKEN ayrı ayrı, işaretsiz-kutu (pre-ticked yasak) onayıyla alınır; rıza kaydı (timestamp + metin versiyonu + tarafların user_id'si) `witness_consents` tablosunda tutulur.
- **Veri minimizasyonu (paylaşılan KÜME sabit ve dar):** rutin adı (veya takma ad), gün bazında tamamlanma ✓/—, güncel streak sayısı, tepki emojisi. Sağlık değerleri, journal, finans, konum, saat damgası ASLA paylaşılmaz; şema bu alanları İÇERMEZ (yanlışlıkla genişleme = migration + bu spec'in revizyonu demektir).
- **Geri çekme:** İki taraf da tek dokunuşla bağı koparabilir → `witness_links` + `shared_routines` + `witness_reactions` kaskad SİLİNİR (soft-delete değil); karşı tarafa nötr bildirim ("bağ sonlandı"). Rıza geri çekme, çekme öncesi işlemenin hukukiliğini etkilemez (metinde belirtilir).
- **Saklama:** Tepkiler 90 gün sonra otomatik purge (pg_cron). Hesap silme akışı (delete-account edge function) witness tablolarını kaskada DAHİL EDER — mevcut silme fonksiyonuna tablo eklenmeden witness SHIP EDİLEMEZ (release blocker olarak işaretle).
- **Yurt dışı aktarım (KVKK m.9):** Supabase EU/Almanya bölgesi (mevcut altyapı); aktarım Supabase DPA + SCC kapsamında. Rıza metninde "veriler AB'de barındırılır" cümlesi yer alır.
- **Aydınlatma:** Privacy policy'ye "Tanık (Witness) Özelliği" bölümü eklenir (taslak aşağıda); davet ekranında kısa katmanlı bildirim + tam metne link.
- **Yaş:** Uygulamanın yaş derecesine tabidir; witness için ek yaş kapısı v1'de yok (not: ileride okul/aile senaryoları gelirse yeniden değerlendir).

### Privacy policy ek bölümü (taslak — feature ship'inde docs/legal'e işlenecek)
TR: "**Tanık özelliği (opsiyonel):** Davet ettiğin kişiler yalnızca seçtiğin rutinlerin adını (veya verdiğin takma adı), günlük tamamlanma durumunu ve seri sayını görür; sağlık değerlerin, günlüklerin ve diğer verilerin asla paylaşılmaz. Paylaşım açık rızanla başlar, istediğin an tek dokunuşla sonlanır ve paylaşılmış kayıtlar her iki taraftan silinir. Veriler AB (Almanya) sunucularında barındırılır."
EN: "**Witness feature (optional):** People you invite see only the name (or alias) of the routines you choose, their daily completion status, and your streak count; your health values, journals and other data are never shared. Sharing starts with your explicit consent, ends any time with one tap, and shared records are deleted on both sides. Data is hosted in the EU (Germany)."

**Sıralama:** Twin görselleştirme (3.1) ve widget'lardan SONRA; retention temeli oturmadan sosyal eklemek erken. Implementasyon başlangıcında bu spec güncel KVKK/GDPR çerçevesiyle birlikte uygulanır.
