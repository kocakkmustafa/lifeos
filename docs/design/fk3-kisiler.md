# FK3 — Anlatıdaki kişiler ve kişi kartı (2026-11-02)

_Durum: kurucu kararı "Olsun, cihazda" (2026-11-02) ile uygulandı. Kişi kartı ve ilişki geçmişi yalnız cihazda; kart yalnız kullanıcı onayıyla açılır; ilişkiler kategorisi kapatılabilir._

## Kayıtlı kararla ilişki

Tasarım belgesi (`anlati-alan-mentor.md` §4 şema tablosu) `relationship_note` için şunu söylüyor: "Kişi adı metinde kalır; ayrı kişi varlığı yok (ilk sürüm)". FK3 bu kararı değiştirir; kurucu 2026-11-02'de cihazda kalmak şartıyla onayladı.

## Uygulanan

| Parça | Dosya |
|---|---|
| Öneri motoru (saf, yazmaz; K3 kapalıysa boş) | `lib/features/brain/domain/people_suggest.dart` |
| Kart modeli + `linkPeople` (aynı ad tek kart, gün+metin tekrarı yok, 140 karakter kesit, en çok 200 anma) | `lib/features/brain/domain/person_card.dart` |
| Saklama: şifreli ana Hive kutusu, `people_cards_v1`; ağ yolu yok | `lib/features/brain/data/people_store.dart` |
| Onay kartı "Kişi kartına bağla (isteğe bağlı)" çipleri, varsayılan seçili değil | `capture_confirm_sheet.dart` |
| Bağlama yalnız kayıtlar yazıldıktan sonra (`written > 0`) | `capture_bar.dart` |
| Ayarlar → Kişiler (`/settings/people`): kart listesi, ayrıntı, silme onayı; K3 kapalıysa kartlar gizli, açıklama görünür | `people_screen.dart` |
| Testler | `test/features/brain/people_cards_test.dart` |

Karar 2 (yer): Ayarlar'da Hafıza satırının altı. Karar 3 (rol): rol sözcüğü ayrı kart, `isRole` işaretli. Karar 4 ve 5 (kişi bazlı içgörü, `narrative_extract` şeması) bu sürümde yok.

## İlk taslakta olan (öneri motoru)

`lib/features/brain/domain/people_suggest.dart` — saf, yerel, yazmayan öneri motoru:

- Yalnız açık ilişki ipucuyla öneri üretir: TR "Ayşe'yle", "Ayşe ile", rol sözcükleri ("annem", "eşim"…); EN "with/met/called/texted/visited/saw Anna", "Anna and I", "my mom"….
- Cümle başındaki büyük harf tek başına kişi sayılmaz; gün ve ay adları dışlanır.
- En çok 3 öneri, tekrar yok.
- K3 "ilişkiler" kategorisi mentör hafızasında kapalıysa **boş döner**.
- Hiçbir şey saklamaz ve göndermez.

## Akış

1. Kayıt çubuğunda ya da günlükte metin onaylanırken onay kartı "Kişiler" satırında öneri çiplerini gösterir: "Ayşe → kişi kartına bağla". Varsayılan **seçili değildir**; onaysız yazma yok.
2. Bağlanan kişi, cihazdaki şifreli kutuda (`HiveService` hassas kutuları ya da beyin DB'si, SQLCipher) bir kişi kaydı alır: ad/rol, ilk görülme, bağlı kayıt kimlikleri. Sunucuya gitmez; MCP kapsamına "ilişkiler" kategorisiyle ve yalnız açıkça seçilirse girer.
3. Kişi kartı (Ayarlar → Hafıza altında ya da Alanlar → Yaşam): kişinin geçtiği günler ve notlar, kaynağıyla. Kart silinebilir; silmek bağlantıları kaldırır, notları silmez.
4. K3 "ilişkiler" kapatılırsa: öneri durur, kartlar gizlenir, mentör ve MCP bu verilere dokunmaz.

## Kararların ilk hâli (kayıt için)

1. Ayrı kişi varlığı: evet mi, ilk sürüm kararı korunsun mu?
2. Kişi kartının yeri: Hafıza ekranı mı, Yaşam alanı mı?
3. Rol sözcükleri ("annem") ad gibi ayrı kart mı, yoksa ada bağlanabilen etiket mi?
4. İçgörü motoru kişi bazlı örüntü çıkarsın mı ("Ayşe'yle görüştüğün günler ruh hâli")? Hassas — K3 ve kaynak gösterme şartıyla.
5. AI açıkken `narrative_extract` kişi adını ayrı alan olarak döndürsün mü (şema değişikliği)?
