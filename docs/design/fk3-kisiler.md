# FK3 — Anlatıdaki kişiler ve kişi kartı (taslak, 2026-11-02)

_Durum: TASLAK. Bu PR yalnız öneri motorunu getirir; kişi kartı, saklama ve arayüz aşağıdaki kararlardan sonra yazılır._

## Kayıtlı kararla ilişki

Tasarım belgesi (`anlati-alan-mentor.md` §4 şema tablosu) `relationship_note` için şunu söylüyor: "Kişi adı metinde kalır; ayrı kişi varlığı yok (ilk sürüm)". FK3 bu kararı değiştirir. **Değişikliği kurucu onaylamalı.**

## Bu PR'da olan

`lib/features/brain/domain/people_suggest.dart` — saf, yerel, yazmayan öneri motoru:

- Yalnız açık ilişki ipucuyla öneri üretir: TR "Ayşe'yle", "Ayşe ile", rol sözcükleri ("annem", "eşim"…); EN "with/met/called/texted/visited/saw Anna", "Anna and I", "my mom"….
- Cümle başındaki büyük harf tek başına kişi sayılmaz; gün ve ay adları dışlanır.
- En çok 3 öneri, tekrar yok.
- K3 "ilişkiler" kategorisi mentör hafızasında kapalıysa **boş döner**.
- Hiçbir şey saklamaz ve göndermez.

## Önerilen akış (karar sonrası)

1. Kayıt çubuğunda ya da günlükte metin onaylanırken onay kartı "Kişiler" satırında öneri çiplerini gösterir: "Ayşe → kişi kartına bağla". Varsayılan **seçili değildir**; onaysız yazma yok.
2. Bağlanan kişi, cihazdaki şifreli kutuda (`HiveService` hassas kutuları ya da beyin DB'si, SQLCipher) bir kişi kaydı alır: ad/rol, ilk görülme, bağlı kayıt kimlikleri. Sunucuya gitmez; MCP kapsamına "ilişkiler" kategorisiyle ve yalnız açıkça seçilirse girer.
3. Kişi kartı (Ayarlar → Hafıza altında ya da Alanlar → Yaşam): kişinin geçtiği günler ve notlar, kaynağıyla. Kart silinebilir; silmek bağlantıları kaldırır, notları silmez.
4. K3 "ilişkiler" kapatılırsa: öneri durur, kartlar gizlenir, mentör ve MCP bu verilere dokunmaz.

## Açık kararlar (kurucu)

1. Ayrı kişi varlığı: evet mi, ilk sürüm kararı korunsun mu?
2. Kişi kartının yeri: Hafıza ekranı mı, Yaşam alanı mı?
3. Rol sözcükleri ("annem") ad gibi ayrı kart mı, yoksa ada bağlanabilen etiket mi?
4. İçgörü motoru kişi bazlı örüntü çıkarsın mı ("Ayşe'yle görüştüğün günler ruh hâli")? Hassas — K3 ve kaynak gösterme şartıyla.
5. AI açıkken `narrative_extract` kişi adını ayrı alan olarak döndürsün mü (şema değişikliği)?
