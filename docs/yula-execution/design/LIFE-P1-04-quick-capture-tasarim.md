# LIFE-P1-04 — Share extension / Quick Capture: kapsam ve tasarım notu

Durum: TASARIM (kod yok) · Tarih: 2026-11-14 · Taban: develop a21c8a5c · Bağımlılık: P0 (capture hattı)

## 0. Mevcut durum (repodan okundu)
- Hızlı yakalama hattı hazır: `capture_bar.dart` → `parseCaptureCandidates` (deterministik, yerel) → onay sheet → `captureCommitProvider.commit` (LIFE-P0-03 aday deposu, çift-yazma/ikiz kapısı).
- `quick_capture_launch.dart`: `lifeos://capture?voice=1` derin bağlantısı yalnız mikrofonu açar; `VoiceCaptureRequest` Notifier kalıbı (kilit açıkken tek tüketim) paylaşım için örnek alınabilir.
- iOS hedefleri: `Runner`, `RunnerTests`, `LifeOSWidget` (WidgetKit). App Group zaten var: `group.com.mustafakaankocak.lifeos` (Runner + LifeOSWidget entitlements). `Runner.entitlements` içindeki not: grup App ID'ye atanmazsa profil HealthKit'i de düşürüyor (2026-06 dersi).
- iOS dağıtım hedefi 16.0/17.0 (Runner farklı konfig), Podfile `use_frameworks! :linkage => :static`, projede `FlutterGeneratedPluginSwiftPackage` (hibrit SwiftPM + CocoaPods).
- Android: MainActivity'de yalnız MAIN/LAUNCHER ve `io.supabase.lifeos` VIEW filtresi; ACTION_SEND yok. `pubspec`'te paylaşım/intent alıcı paketi yok (`home_widget ^0.7.0` var).
- `lifeos://` şeması Info.plist'te kayıtlı (CFBundleURLTypes `...lifeos.capture`).

## 1. iOS — Share Extension
Gerekenler:
- Yeni hedef `LifeOSShare` (App Extension, `com.apple.share-services`), bundle id `<Runner id>.share`; yeni App ID + provisioning profili.
- Info.plist: `NSExtension` → `NSExtensionPointIdentifier=com.apple.share-services`, `NSExtensionPrincipalClass` (Swift UIViewController) veya MainInterface storyboard, `NSExtensionAttributes/NSExtensionActivationRule` (SUBQUERY: `NSExtensionActivationSupportsText`, `...WebURLWithMaxCount=1`, `...ImageWithMaxCount=1`; "true" kuralı App Store'da ret sebebi).
- Entitlement: `com.apple.security.application-groups` = mevcut grup (yeni grup gerekmez); Runner'a ek entitlement gerekmez.
- Extension HealthKit/keychain almaz; yalnız paylaşılan içeriği App Group'a yazar.

Veri köprüsü seçenekleri:
| Seçenek | Artı | Eksi |
|---|---|---|
| A. Yerel Swift extension + App Group (UserDefaults suite JSON kuyruğu; görsel için grup konteynerine dosya) + Flutter tarafında mevcut `home_widget`/yeni küçük MethodChannel ile okuma | Yeni bağımlılık yok; yerleşik App Group yeniden kullanılır; kontrol bizde | Swift kodu bakımı; extension UI'sını biz yazarız |
| B. `receive_sharing_intent` | Hazır Flutter API (iOS+Android tek paket) | Bakım durumu BELİRSİZ (pub.dev bu oturumda sorgulanmadı); iOS tarafı Pods'a ek bağımlılık, Share hedefi yine elle kurulur (`RSIShareViewController`); hibrit SwiftPM+CocoaPods'ta uyum doğrulanmadı |
| C. `share_handler` | B'ye benzer, daha yeni | Aynı belirsizlik; doğrulanmadı |
Öneri: A (iOS) — hedef zaten elle kurulacak, paket iOS'ta yükü azaltmıyor; Android için paket gerekmez (bkz. 2). Bağımlılık eklemek kurucu kararı (bkz. 5).

Hibrit yapı riski: yeni hedef `project.pbxproj`'u elle değiştirir (en riskli kısım; Xcode GUI ile ekleyip diff gözden geçirilmeli). Extension Flutter/Pods bağlamaz (saf Swift + UIKit) → `Podfile`'a hedef eklemek GEREKMEZ, SwiftPM paketleriyle çakışma riski düşük. Flutter'ın "Embed Foundation Extensions" aşaması sırası döngüsel bağımlılık üretebilir (bilinen Xcode 15+ sorunu) → build phase sırası Runner'da doğrulanmalı.

İmzasız derleme / simülatör:
- Doğrulanır: hedefin derlenmesi (`xcodebuild -sdk iphonesimulator CODE_SIGNING_ALLOWED=NO`), Info.plist anahtarları, `.appex`'in `PlugIns/` içine gömülmesi, Swift birim testi (paylaşılan içeriği ayrıştırma + kuyruk yazma), Dart tarafı.
- Doğrulanamaz: App Group'un gerçek paylaşımı (simülatör grup konteynerini imzasız da verebilir ama entitlement doğrulaması yok), profil/entitlement dökümü, paylaşım sayfasında görünme güvenilirliği, TestFlight/ASC ingestion. Entitlement dump + cihaz doğrulaması olmadan ASC'ye build YÜKLENMEZ (Runner.entitlements kuralı).

## 2. Android
- MainActivity'ye: `ACTION_SEND` + `DEFAULT`, `<data android:mimeType="text/plain"/>` ve `image/*` (ayrı filtre; çoklu için `SEND_MULTIPLE` kapsam dışı). `launchMode`/yeni intent: MainActivity'de `onNewIntent` + `getIntent()` okunur.
- Flutter köprüsü: mevcut yerel kod desteği (TellTileService, widget) var; Kotlin'de `EXTRA_TEXT`/`EXTRA_STREAM` okuyup MethodChannel + EventChannel ile Dart'a ver; görsel URI'si uygulama önbelleğine kopyalanır (içerik URI izni geçicidir). Paket gerekmez.
- Soğuk açılış ve sıcak `onNewIntent` iki yol da test edilir; app kilidi arkasında içerik bellekte bekler, kilit açılınca tüketilir.

## 3. Dart tarafı
- Yeni `SharedCaptureInbox` Notifier (kalıp: `VoiceCaptureRequest`): `{text?, url?, imagePath?}` kuyruğu; yerel kanaldan beslenir; `Today` ekranı görünür ve kilit açıkken `consume()` eder.
- Metin/URL: `capture_bar` akışına gider = metin alanına taslak olarak yazılır, kullanıcı gönder'e basınca mevcut `parseCaptureCandidates` → onay sheet → `captureCommitProvider`. URL tek başına aday üretmezse "not olarak kaydet" adayı ya da boş taslak; ağ ÇAĞRISI YOK (başlık çekme yapılmaz).
- Görsel: yalnız mevcut fiş taramasının (FK6) yerel OCR yoluna verilir; yeni ağ yolu yok.
- Gizlilik: tümü cihazda; paylaşılan içerik AI'ya YALNIZ AI özelliği zaten açıksa ve mevcut capture hattı bunu kendi ayarıyla yapıyorsa gider; paylaşıma özel yeni AI/ağ yolu açılmaz. Kuyruk dosyaları işlendikten sonra silinir (App Group + önbellek).
- Güvenlik/onay: hiçbir şey kendiliğinden yazılmaz (FK7 ilkesi aynı). Onay sheet'i zaten ZORUNLU; kayıt sonrası mevcut "geri al" yolu/ikiz kapısı kullanılır; yeni geri alma UI'si gerekmez (varsa snackbar eylemi yeniden kullanılır). Giriş uzunluğu üst sınırı (örn. 4k karakter) ve görsel boyut sınırı.

## 4. Üç aşamalı bilet önerisi
**LIFE-P1-04a — Dart alıcı + Android** (kod, CI doğrulanabilir)
- `SharedCaptureInbox` + Today tüketimi + Kotlin ACTION_SEND köprüsü + manifest filtreleri.
- Kabul: (1) widget/birim testi: kuyruk → taslak → onay sheet, kilitliyken tüketilmez; (2) metin/URL/görsel için ayrıştırma birim testleri; (3) ağ/AI çağrısı yok (test: sahte istemci çağrılmaz); (4) `flutter analyze` + testler yeşil, mevcut iOS derlemesi etkilenmez; (5) emülatörde soğuk+sıcak paylaşım ekran görüntüsü (kanıt yolu).
**LIFE-P1-04b — iOS Share Extension hedefi** (pbxproj; yalnız PO onayıyla)
- `LifeOSShare` hedefi + Info.plist/NSExtension + mevcut App Group + Swift yazıcı + Dart okuma köprüsü (MethodChannel/`home_widget` App Group okuma).
- Kabul: (1) imzasız simülatör derlemesi yeşil (`CODE_SIGNING_ALLOWED=NO`), `.appex` PlugIns içinde; (2) Runner hedef/embed phase diff'i incelendi, hibrit SwiftPM+Pods çözümü bozulmadı (`pod install` + tam derleme); (3) Swift/Dart birim testleri; (4) Runner entitlements değişmedi, extension'a yalnız mevcut grup eklendi.
**LIFE-P1-04c — Cihaz testi ve yayın kapısı**
- Gerçek iPhone + Android cihaz: Safari/Notlar/Fotoğraflar'dan paylaşım; kilitli/açık uygulama; entitlement dump.
- Kabul: (1) `codesign -d --entitlements` çıktısı: Runner+LifeOSWidget+LifeOSShare grup + HealthKit tam; (2) cihaz ekran görüntüleri/video yolları; (3) TestFlight/ASC işlemi ayrı onay.

## 5. Kurucu/PO kararı gerekenler
1. Yeni bağımlılık: yok (öneri A) mi, yoksa `receive_sharing_intent`/`share_handler` mı? (bakım durumu doğrulanmadı).
2. App Group kimliği: mevcut `group.com.mustafakaankocak.lifeos` yeniden kullanılsın mı (öneri: evet).
3. Apple Developer portal işi (sır değil): yeni App ID (`...share`), App Group atamaları, provisioning profili; kurucu/portal sahibi yapar.
4. P1-04b'nin `project.pbxproj`/entitlement değişikliğine ve cihaz testine onay; kapsam: yalnız metin+URL mi, görsel de mi (öneri: ilk sürümde metin+URL+tek görsel).
5. Paylaşımla gelen içeriğin AI'ya gitmesi: hiçbir zaman mı, yoksa yalnız AI açıkken mevcut yolla mı (öneri: ikincisi).
