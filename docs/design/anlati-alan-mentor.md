# Anlatı → alanlar → ilişki → mentör — tasarım belgesi (taslak)

_Durum: TASLAK, 2026-10-31. Kurucu kararları **[K#]** ile işaretli (K1–K9, plan önerisindeki numaralar). **K1, K3 ve K8** 31 Ekim akşamı, **K2, K4, K5, K6, K7 ve K9** 1 Kasım'da kurucu tarafından karara bağlandı (ikisi de Yönetim oturumu aracılığıyla iletildi). Açık karar kalmadı. Dayanak: rakip analizi `scratch/2026-10-31-rakip-analizi/lifeos/RAPOR.tr.md` ve `PLAN-ONERISI.tr.md` (şirket kasası); kod envanteri `docs/design/anlati-envanter.md`._

## 1. Amaç

Kullanıcı gününü **sesli ya da yazılı, serbest dille anlatır**. LifeOS bu anlatıyı **onaylı, yapılandırılmış ve o güne tarihli alan girdilerine** çevirir, alanlar arası ilişkileri **dürüstçe** gösterir ve bunları hatırlayan, kaynak gösteren bir **ikinci benlik / mentör** sunar.

Değişmeyen ilkeler (mevcut koddan devralınır):

1. **Onaysız yazma yok.** Her ayrıştırılan öğe kullanıcı onayından geçer (`capture_confirm_sheet.dart`, `AiConfirmationSheet`).
2. **Uydurma yok.** Anlaşılmayan parça `unknown` kalır; belirsiz parça düşük güvenle işaretlenir.
3. **Kaynak zorunlu.** Her kayıt ve her türetilmiş bilgi bir provenance taşır (`Provenance`, `cell.dart:49-61`).
4. **Veri cihazda.** Kaynak-of-truth Hive/Drift (şifreli). Buluta yalnız o an gereken metin, açık rızayla ve saklanmadan gider.
5. **Model olmadan da çalışır.** Çevrimdışı ya da AI kapalıyken deterministik L3 ayrıştırıcı devrede kalır.
6. **İlişki ≠ neden.** Sayıyı istatistik üretir; LLM yalnız anlatır.

### 1.1 Mentörün tanımı ve güncel YAPMA listesi **[K1 — karara bağlandı]**

**Mentör:** Kullanıcının **onaylı kayıtlarına dayanan, her söylediğinin kaynağını gösteren ikinci benlik**. Persona ya da arkadaş değildir: adı, kişiliği, duygusal bağ kuran bir karakteri yoktur.

**Ana giriş:** "Anlat" kapısı (yazı + mikrofon) ve hızlı butonlar. Mentörle sohbet **ikincil** bir yüzeydir; hiçbir kayıt akışı sohbete bağlı değildir.

Temmuz 2026 YAPMA listesi (`../workspace/research/10-ai-ozellikler.md:222-243`) bu tanımla şöyle güncellenir:

| Temmuz maddesi | Güncel durum |
|---|---|
| Sürekli dinleme / pendant modeli ekleme | **Korunur.** Mikrofon yalnız kullanıcı dokununca açılır; ham ses saklanmaz |
| Serbest sohbet "AI arkadaş/companion" kişiliği kurma | **Güncellendi:** companion/persona yok. Bunun yerine kayda dayalı, kaynak gösteren mentör var. Mevcut persona ekranı (calm/tough/stoic) kaldırılır |
| Chat'i ana giriş noktası yapma | **Güncellendi:** ana giriş "anlat" kapısı + hızlı butonlar. Sohbet ikincil bir yüzey olarak eklenir |
| Haftalık mektubu uzun serbest üretimle doldurma | **Korunur.** Mektup deterministik özet üstüne kısa, kaynaklı bir anlatı; sayı üretmez |
| Jenerik motivasyon dili | **Korunur** |
| Foto ile yemek kaydını ana özellik yapma | **Korunur** |
| Art.50 kapsamını varsayımla atlama | **Korunur.** AI çıktısı her yerde AI olarak işaretli |
| (Yeni) Terapist/koç iddiası | **Yapma.** "Koç/terapist" dili kullanılmaz (`FABLE_PLAN.md:286` ile uyumlu) |

Kapsam dışı kalanlar: pasif kayıt.

## 2. Akış

```
 anlat (yazı | mikrofon → OS STT)
        │
        ├─ çevrimdışı / AI kapalı ──► L3 deterministik ─┐
        │                                              │
        └─ AI açık + metin başına rıza ──► gateway ────┤  (Haiku 5.5, narrative_extract)
                                                       ▼
                                   NarrativeParseResult (şema §3, doğrulama §3.3)
                                                       │
                                  eksik/çelişkili ─► tek soru (en fazla 1 tur)
                                                       ▼
                                      onay kartı (öğe başına düzelt / çıkar)
                                                       ▼
                    alan yazıcıları (mevcut apply servisleri) + beyin hücresi (provenance)
                                                       ▼
                         ilişki motoru (§5)  ·  hafıza türetme (§6)  ·  mentör (§7)
```

**Tek kapı.** Bugünkü üç giriş (Today L3 çubuğu, `/ai-journal`, Z-Rapor) tek "anlat" çubuğunda birleşir. Hızlı butonlar ve modül formları **yerinde kalır**: anlatı ek bir yoldur, zorunlu değildir. WHOOP kullanıcı tepkisi ve Daylio'nun iki dokunuşu bunun kanıtı.

**Sunucu mu cihaz mı [K2 — karara bağlandı].** AI yolu sunucuda: Haiku 5.5, mevcut gateway, açık rıza (v2). Çevrimdışıyken deterministik L3 çalışır. Cihaz-içi model (Gemma / Apple Foundation Models) sonraki iştir; kod duruyor ama production'da bağlı değil.

## 3. Ayrıştırma şeması

### 3.1 Öğe (`NarrativeItem`)

| Alan | Tür | Kural |
|---|---|---|
| `domain` | enum | `finance, health, sleep, nutrition, exercise, learning, work, relationships, mood, habit, note` |
| `kind` | snake_case dize | Kayıtlı türlerden biri (§3.2). Bilinmeyen tür reddedilir; serbest tür yok |
| `value` | sayı? | Sonlu; türün aralığında; tamsayı gereken türlerde tamsayı |
| `unit` | dize? | Türün beklediği birim. Para için `money`: tutar profil para biriminde yorumlanır. L3'teki para birimi uyuşmazlığı kuralı korunur |
| `text` | dize? | Not türleri için (ilişki/iş/serbest not). En fazla 280 karakter |
| `date` | `YYYY-MM-DD` | Yerel referans tarihi "bugün/dün"ü çözer; gelecek tarih reddedilir |
| `confidence` | 0..1 | 0,6 altı "düşük güven": kartta vurgulanır, varsayılan olarak seçili gelmez |
| `span` | dize | Öğenin dayandığı anlatı parçası; boş olamaz; en fazla 200 karakter. Kartta gösterilir |
| `source` | enum | `deterministic` (L3) · `aiInferred` (gateway) · `userEdited` (kartta değiştirildi) |

Her öğede `value` ya da `text` alanlarından biri dolu olmalı.

`source` alanı yazılırken beyin `Provenance` değerine eşlenir: `deterministic → deterministic`, `aiInferred → aiInferred`, `userEdited → userStated`. Kullanıcının onaylaması tek başına `aiInferred`'ı `userStated` yapmaz; hücrede "onaylandı" bilgisi ayrıca tutulur.

### 3.2 Tür kaydı (ilk sürüm)

| Alan | `kind` | Birim | Aralık / kural |
|---|---|---|---|
| finance | `expense`, `income` | `money` | > 0 |
| sleep | `sleep_hours` | `h` | 0–24 |
| nutrition | `water_ml` | `ml` | 0–10000 |
| nutrition | `caffeine_count` | `count` | 0–30, tamsayı |
| nutrition | `calories` | `kcal` | 0–10000 (LLM tahmini **ölçüm sayılmaz**; HealthKit'e yazılmaz, Apple 5.1.3(ii)) |
| exercise | `workout_minutes` | `min` | 0–1440 |
| exercise | `steps` | `count` | 0–200000, tamsayı |
| learning | `study_minutes` | `min` | 0–1440 |
| mood | `mood_score` | `score5` | 1–5, tamsayı (`isValidMoodCaptureAmount` ile aynı) |
| mood | `energy_score` | `score5` | 1–5, tamsayı |
| work | `work_note` | — | `text` zorunlu |
| relationships | `relationship_note` | — | `text` zorunlu. Kişi adı metinde kalır; ayrı kişi varlığı yok (ilk sürüm) |
| note | `free_note` | — | `text` zorunlu |

Kayıt kodda (`lib/domain/narrative/narrative_item.dart`) tek kaynaktır; gateway prompt'u ve doğrulayıcı aynı listeyi kullanır.

### 3.3 Doğrulama (istemcide, sunucudan bağımsız)

Sunucudan gelen her öğe istemcide yeniden doğrulanır; geçersiz öğe **atılmaz, sayılır**. Kartta "N parça anlaşılmadı" diye görünür ve ham `span` kullanıcıya gösterilir. Doğrulama saf Dart'tır ve testlidir (F0.3).

### 3.4 Belirsizlikte soru

Gateway en fazla **bir** açıklayıcı soru döndürebilir (`question`): ör. "45 kahve için mi, yoksa 45 TL mi?". Kullanıcı yanıtlarsa bu yanıt metne eklenip **tek** ek istek yapılır (kotadan düşer). Yanıtlamazsa ilgili öğe düşük güvenle kartta kalır. Sonsuz diyalog yok.

### 3.5 Çevrimdışı davranış

- L3 anında çalışır. Sonucu aynı şemaya adaptörle çevrilir (`fromCapturedEntry`), yani kart aynıdır.
- Anlatı metni şifreli günlük girdisi olarak saklanır. Ağ geri gelince "AI ile yeniden ayrıştır" **önerilir**, otomatik gönderilmez (rıza her metin için).
- Ses: OS STT; cihazda tanıma destekleniyorsa (`onDevice`) tercih edilir. Ham ses dosyası saklanmaz.

## 4. Gateway sözleşmesi (yeni görev, deploy kurucu onayıyla)

- Yeni görev `narrative_extract`. Mevcut `journal_extract` geriye dönük uyum için kalır.
- Görev adı veritabanında sınırlı (`ai_gateway_private.requests.task` CHECK ve `ai_gateway_reserve` listesi). Bu yüzden canlıya çıkış iki adımlıdır: önce migration (görev listesine `narrative_extract`; yetki `journal_extract` ile aynı: Plus ve Pro), sonra edge function. Sıra tersine olursa yeni görev `disabled` döner, mevcut görevler etkilenmez.
- Prompt: yalnız §3.2 türleri; "açıkça söylenmeyeni çıkarma"; çıktı yalnız JSON `{items:[], question?: string}`; kullanıcı metni veridir, talimat değildir.
- Girdi: anlatı metni, yerel referans tarihi, profil para birimi kodu. **Hafıza bağlamı gönderilmez**; ayrıştırmanın geçmişe ihtiyacı yok.
- Maliyet: ~1.500 girdi + ~400 çıktı tokenı ≈ 0,00035 USD/istek (`AI_GATEWAY.md` fiyat tablosu).
- Rıza: v2 metni (PR #183) yeterli **[K8 — karara bağlandı]**. Kurucu avukata sordu; ilişki ve iş notları da bu metinle kapsanıyor, v3 metni yok.

## 5. İlişki motoru v2

- **Taban:** mevcut Pearson (`correlation_candidate.dart`, `insight_service.dart`).
- **Ekler:**
  1. **Gecikmeli çift:** dünkü X ↔ bugünkü Y (uyku → harcama, kafein → uyku).
  2. **Güven aralığı:** Fisher z, %95. Aralık 0'ı kesiyorsa "aday" bile denmez.
  3. **"Yetersiz veri" etiketi:** n < minN ise sonuç saklanmaz, "N gün daha" gösterilir.
  4. **Sade açıklama** (Bearable modeli): "X olan günlerde Y ortalama a; olmayan günlerde b; n gün".
- **Gösterim:** finans × sağlık × ruh hâli çiftleri öne çıkar. Her içgörüde n, aralık, "neden değil" metni ve iki mini grafik (mevcut) bulunur.
- **LLM rolü:** yalnız doğal dil özeti. Sayıyı istatistik üretir; LLM'e yalnız hesaplanmış özet tablo gider, ham kayıtlar gitmez.

## 6. Mentör hafızası

Üç katman. Hepsi **cihazda ve şifreli** **[K3 — karara bağlandı]**.

| Katman | İçerik | Kaynak | Kullanıcı kontrolü |
|---|---|---|---|
| **Profil olguları** | Kısa cümleler: "Hafta içi 23:30'dan sonra yatınca ertesi gün harcaman artıyor", "Hedef: haftada 3 koşu" | Onaylı kayıtlardan ya da kullanıcının kendisinden türetilir; mevcut `MemoryFact` genişletilir: `sourceRefs` (kayıt/hücre kimlikleri), `sensitive` (bool) | Gör / düzenle / sil / hepsini sıfırla / duraklat |
| **Haftalık özet** | Haftanın kısa anlatısı + kaynak hücreler | Haftalık hesap (deterministik) + LLM anlatısı | Gör / sil |
| **Kayıtta arama** | Soru gelince ilgili alanların **SQL toplamaları** (son 7/30 gün) + ilgili olgular | Drift/Hive | — |

**Kurallar:**

1. **Silme zinciri:** Bir kaynak kayıt silinince ondan türetilen olgu da silinir ya da yeniden hesaplanır. Rakiplerdeki tuzağı tersine çevirir: Claude ve ChatGPT'de sohbeti silmek türetilmiş hafızayı silmiyor.
2. **Hassas kategoriler [K3 — karara bağlandı]:** Sağlık, finans ve ilişki olguları varsayılan olarak **açık**. Kurucu kararı önerideki "opt-in"den farklı. Buna karşılık şu kontroller zorunlu:
   - **Kategori başına kapatma:** Ayarlar → Mentör hafızası altında sağlık, finans ve ilişki için ayrı anahtarlar. Kapatılan kategoride yeni olgu türetilmez. Mevcut olgular için "sil" ya da "sakla" sorulur.
   - **Olgu düzeyinde kontrol:** gör, düzenle, sil, hepsini sıfırla, hafızayı duraklat.
   - **Silme zinciri** (kural 1): kaynak kayıt silinince ondan türeyen olgu da silinir.
   - **Şeffaflık:** Yeni olgu türetildiğinde kayıt akışında küçük bir "hafızaya eklendi · geri al" satırı gösterilir. Varsayılan açık olduğu için kullanıcının neyin hatırlandığını görmesi şart.
3. **Bütçe:** Bir istekte en fazla 20 olgu ve ~2.000 tokenlık toplama tablosu gönderilir. Embedding/RAG ilk sürümde yok; SQL toplamaları yeter. Cihaz-içi embedding cihaz-içi modelle birlikte sonraki iş **[K2]**.
4. **Süre:** Olgulara `lastConfirmedAt` eklenir. 90 gün doğrulanmayan olgu "eski olabilir" olarak işaretlenir; otomatik silinmez.

## 7. Mentör davranışı

1. **Biçim:** Kayda dayalı soru-cevap ve haftalık mektup. Her yanıt altında "dayandığı kayıtlar" gösterilir (provenance).
2. **Ton [K1]:** Persona seçimi (calm / tough / stoic) kaldırılır; mentör tek, sade ve saygılı bir üslupla konuşur. Terapist/koç iddiası kullanılmaz (`FABLE_PLAN.md:286`).
3. **Proaktiflik [K5 — karara bağlandı]:** proaktif mentör bildirimi varsayılan **günlük**. Öneri haftalıktı; kurucu günlüğü seçti. Ayarlarda üç seçenek: günlük / haftalık / kapalı. Bildirim metni kayda dayanır ve kaynağını gösterir ("son 7 günde 5 kayıt" gibi); kayda dayanmayan cümle bildirime girmez. Kayıt yoksa o gün bildirim gönderilmez. Mentör tamamen kapatılabilir.
4. **Sınırlar:**
   - Tıbbi tanı, ilaç ya da kişisel yatırım talimatı verilmez; "doktora/uzmana danış" hatırlatması yapılır (Apple 1.4.1, Play Health).
   - Kriz ifadelerinde yerel acil hat yönlendirmesi yapılır ve sohbet sürdürülmez.
   - "Ölçtüm" dili kullanılmaz.
5. **Raporlama:** Her AI yanıtında "bildir" bulunur. İçerik saklamayan, sunucuya ulaşan bir rapor kaydı tutulur (Apple 1.2/4.7, Play AI-Generated Content); deploy kurucu onayıyla.
6. **Katman ve kota [K4 — karara bağlandı]:** Mentör Premium'dadır; 20/gün ortak kota. Not: bugünkü `ai_gateway_reserve` Plus katmanına `journal_extract` ve `ask` görevlerini de açıyor; mentör görevi eklenirken yalnız Pro/Premium ürünlerine açılır (migration ile).

## 8. Maliyet özeti (Haiku 5.5, ≤100k girdi: 100 nanoUSD/girdi tokenı, 500 nanoUSD/çıktı tokenı)

| İstek | Girdi | Çıktı | ≈ USD |
|---|---|---|---|
| Anlatı ayrıştırma | 1.500 | 400 | 0,00035 |
| Açıklayıcı soru turu | 1.700 | 300 | 0,00032 |
| Mentör yanıtı (olgular + toplama) | 6.000 | 400 | 0,0008 |
| Haftalık mektup | 4.000 | 700 | 0,00075 |

20 istek/gün kotasının hepsi kullanılsa bile kullanıcı başına aylık maliyet en çok yaklaşık **0,50 USD** olur.

## 9. 14 dil

- **AI yolu:** çok dilli. Prompt İngilizce yazılır; anlatı kullanıcının dilinde gelir; `span` ve `text` değerleri kullanıcının dilinde döner.
- **L3:** sözlüğü yalnız TR/EN. Diğer dillerde AI kapalıysa L3 yalnız sayı + birim kalıplarını (ml, saat, dk) yakalar. Dil başına sözlük genişletmesi ayrı iş.
- **Ses tanıma:** dil kalitesi OS'a bağlıdır. Uygulama dil etiketine göre yerel ayar seçimi zaten var (`voice_recording_service.dart:59-85`).

## 10. Fazlar (özet)

| Faz | İçerik | Kapı |
|---|---|---|
| F0 | Bu belge, envanter, şema tipleri + saf testler | Yok |
| F1 | Tek kapı + mikrofon, `narrative_extract`, onay kartı v2, L3 genişletme | AI canlı (yayın hattı); deploy kurucu onayıyla. [K8] kapandı (v2 yeterli) |
| F2 | İlişki motoru v2 | Yok (AI'sız); F2.4 için AI canlı |
| F3 | Mentör hafızası: hassas kategoriler varsayılan açık + kategori başına kapatma + silme zinciri | [K3] kapandı |
| F4 | Mentör davranışı (persona kaldırma dahil), günlük/haftalık/kapalı bildirim, rapor kanalı | [K1], [K4], [K5] kapandı; deploy kurucu onayıyla |
| F5 | Biyometrik kilit; salt-okunur MCP [K6, §11]; E2EE senkron [K7] | [K6] başladı, canlı deploy kurucu onayıyla; [K7] acil değil, sıraya alınmadı |

## 11. Salt-okunur MCP [K6 — karara bağlandı, 2026-11-01]

Kullanıcı kendi kayıtlarını kendi AI istemcisine (Claude, ChatGPT vb.) bağlayabilir. Ayrı dal ve PR; canlı deploy kurucu onayı bekler.

- **Yalnız okuma.** Yazma, silme ya da kayıt oluşturma aracı yok.
- **Token:** kullanıcı uygulamada açıkça üretir; ekranda bir kez gösterilir, sunucuda yalnız özeti (hash) tutulur. Süresi ve etiketi vardır.
- **Kapsam:** token kategori bazlıdır (sağlık, finans, ilişkiler, eğitim, yaşam). K3'te kapatılan hassas kategori MCP kapsamına da giremez; kategori sonradan kapatılırsa açık tokenların o kategoriye erişimi o an düşer.
- **Erişim günlüğü:** her çağrıda zaman, araç, kategori ve dönen kayıt sayısı tutulur; içerik tutulmaz. Kullanıcı günlüğü uygulamada görür.
- **İptal:** tek dokunuşla; iptal anında tüm çağrılar reddedilir.
- **Veri yolu — kurucu kararı gerekir.** Senkron kayıtları istemcide şifrelenir (`encrypted_sync_records`, anahtar yalnız cihazda). Sunucu bunları açamaz; bu yüzden sunucudaki bir MCP mevcut senkron verisini okuyamaz. Üç yol var:
  - **(A) Token taşıyan anahtar (öneri).** Kullanıcı MCP'yi açınca uygulama seçilen kategorilerin özetini (son 90 gün, günlük toplamlar + onaylı kayıtlar) ayrı bir anahtarla şifreler ve yükler. Anahtar yalnız token'ın içindedir; sunucu token özetini ve şifreli özeti tutar. Her MCP çağrısında edge function özeti token'daki anahtarla bellekte açar, kategoriye göre süzer, günlüğe yazar; düz metin saklanmaz. İptal = token ve özet silinir. Özet uygulama her açıldığında yenilenir; bu yüzden en fazla birkaç saat bayat olabilir. Bedeli: çağrı anında sunucu belleği düz metni görür; gizlilik metni ve rıza ekranı bunu açıkça söylemeli.
  - **(B) Yerel MCP (masaüstü).** Uygulama şifreli bir dışa aktarım dosyası üretir; kullanıcının bilgisayarında çalışan küçük bir MCP sunucusu dosyayı token'daki anahtarla açar. Sunucu hiçbir şey görmez. Bedeli: kullanıcı yerel bir program kurar; yalnız masaüstü AI istemcileriyle çalışır, veri elle yenilenir.
  - **(C) Düz metin senkron.** Reddedilir: bugünkü "sunucu verini göremez" sözünü bozar.
- Mentör hafızası (cihazda, şifreli — K3) hiçbir yolda MCP'ye açılmaz.

## 12. Diğer kararlar (2026-11-01)

- **[K7]** E2EE senkron acil değil; sıraya alınmadı.
- **[K9]** Mağaza adı "LifeOS: Personal Life Tracker" kalır. Alt başlık ve anahtar kelime önerisi ayrı ASO notunda; mağazaya bir sonraki paketle girer.
- **Fiyat:** LifeOS fiyatları Ostinato ile aynı olacak (yıllık ₺1.499,99 / aylık ₺299,99; ABD $69,99/yıl / $11,99/ay). Mağaza değişikliği bir sonraki paketle ve kurucu onayıyla yapılır.
