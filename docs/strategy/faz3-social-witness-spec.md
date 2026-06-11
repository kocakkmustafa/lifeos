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

## Kararlaştırılacaklar (kullanıcı onayı gerekli — bu yüzden kod YAZILMADI)
1. "Hesapsız kullanım" vaadiyle ilişki: witness zorunlu hesap ister — free'de mi, Plus'ta mı?
2. Rutin adı paylaşımı default açık mı, takma ad mı?
3. KVKK/GDPR: tanık verisi minimal ama yine de kişisel — privacy policy ek bölümü.

**Sıralama önerisi:** Twin görselleştirme (3.1) ve widget'lardan SONRA; retention temeli oturmadan sosyal eklemek erken.
