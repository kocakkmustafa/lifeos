# LIFE-P0-07 — Keşfet usability walkthrough (5 sahte persona)

Yöntem: widget testi (`test/features/home/discover_persona_walkthrough_test.dart`), tr yereli, Bugün → alt bar "Keşfet" → lens kartı. Hedef ekranlar rota yer tutucusudur; gerçek router'ın rota tablosunda beş lens rotasının kayıtlı olduğu `test/domain/discover/discover_lens_test.dart` ile ayrıca doğrulanır. Ortak beklenti: en çok 2 dokunuş, geri dönüş Keşfet'e, hiçbir diyalog/alt sayfa/izin metni/onboarding çıkmaz.

| Persona | Amaç | Adımlar | Beklenen | Test adı | Bulgu |
|---|---|---|---|---|---|
| P1 Yeni kullanıcı (hiç veri yok) | Neler var, görmek | Bugün → Keşfet → Yaşam | `/life-dashboard`; boş durum baskısı yok; geri → Keşfet | `walkthrough P1 yeni kullanici (hic veri yok): Bugün -> Keşfet -> alan in 2 taps` | Kartlar veri sayısı göstermez, boş kullanıcıya baskı yok. |
| P2 Yalnız finans kullanan | 30 gün para akışı | Bugün → Keşfet → Finans | `/finance`; geri → Keşfet | `walkthrough P2 yalniz finans kullanan: ...` | Soru metni ("Önümüzdeki 30 gün para nereye gidiyor?") hedefi doğrudan söylüyor. |
| P3 Sağlık hiç açmayan | Sağlık olmadan yaşam alanına gitmek; Sağlık kartı zorlamıyor mu | Bugün → Keşfet → Yaşam; ayrıca Sağlık kartına dokunuş | Her iki yolda diyalog/izin metni yok; Sağlık altyazısı "Yalnız açtığın sağlık sinyalleri" | `walkthrough P3 saglik hic acmayan: ...`, `P3 health-off persona: Sağlık lens neither asks nor gates` | Sağlık bağlama kartı (mevcut) home'da bölümün altında aynen durur; lens bunu tetiklemez. |
| P4 Öğrenci | Odak ve öğrenme planı | Bugün → Keşfet → Eğitim & İş | `/education`; geri → Keşfet | `walkthrough P4 ogrenci: ...` | "Eğitim & İş" adı mevcut ekran adı "Eğitim" ile tam örtüşmüyor; kabul edilebilir. |
| P5 Varlık sahibi | Garanti/araç | Bugün → Keşfet → Varlıklar | `/assets`; geri → Keşfet | `walkthrough P5 varlik sahibi: ...` | Soru "Garanti, poliçe ve bakım" varlık içeriğini doğru karşılıyor. |

Ek test: `all five lenses reachable from Keşfet in one tap each`.

Genel bulgular
- Alt bar "Alanlar" → "Keşfet" etiket değişimi tek dokunuşluk yolu korur; rotalar aynı.
- Sınır: gerçek cihaz, ekran okuyucu ve büyük yazı ölçümü LIFE-P0-08'e kalır; bu belge widget seviyesindedir.
