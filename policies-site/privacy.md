---
layout: default
title: Gizlilik Politikası — LifeOS
description: LifeOS uygulamasının gizlilik politikası. KVKK ve GDPR uyumlu.
permalink: /privacy.html
---

# LifeOS - Gizlilik Politikası

**Son Güncelleme: 5 Nisan 2026**

## 1. Giriş ve Amaç

Bu Gizlilik Politikası ("Politika"), LifeOS mobil uygulaması ("Uygulama") tarafından kullanıcı verilerinin nasıl toplandığını, kullanıldığını, saklandığını ve korunduğunu açıklar. LifeOS'u kullanarak, bu Gizlilik Politikası'ndaki uygulamaları kabul etmiş olursunuz.

**Geliştirici:** Mustafa Kaan Koçak
**İletişim:** kocakmkaan@gmail.com
**Kurumsal Yapı:** Türk bireysel girişimci/şirket

## 2. Veri İşleme İlkeleri

LifeOS, kullanıcı verilerinin gizliliğine en yüksek önemi vermiştir. Temel ilkelerimiz şunlardır:

- **Veri Minimizasyonu:** Yalnızca gerekli verileri toplarız
- **Yerel Saklama:** Veriler varsayılan olarak cihaz üzerinde şifrelenerek saklanır
- **Şeffaflık:** Hangi verilerin ne şekilde kullanıldığını açık ve anlaşılır şekilde açıklar
- **Kontrol:** Kullanıcılara kendi verilerine ilişkin tam kontrol sağlanır
- **Güvenlik:** Endüstri standardı şifreleme ve güvenlik uygulamaları kullanılır

## 3. Toplanan Veriler

### 3.1 Doğrudan Toplanan Veriler

Uygulamayı kullanırken aşağıdaki veriler cihazınızda oluşturulur ve saklanır:

#### Kişisel Günlük Veriler
- Günlük yazılar ve notlar
- Duygu kayıtları ve ruh hali notları
- Hedef ve amaç tanımlamaları
- Görev ve yapılacaklar listesi
- Anahtarı ve kategoriler
- Tarih ve zaman bilgileri

#### Sağlık ve Fitness Verilerine İlişkin Bilgiler
- Apple HealthKit entegrasyonu aracılığıyla alınan veya cihaz üzerinde oluşturulan veriler:
  - Adım sayısı
  - Kalp atış hızı
  - Uyku verileri
  - Egzersiz aktiviteleri
  - Kalori bilgileri
- Android Health Connect aracılığıyla alınan veriler (üyeler için)

#### Uygulama Kullanım Verileri (Cihaz Üzerinde)
- Uygulama ayarları ve tercihler
- Tema seçimi ve görünüm tercihleri
- Dil ve yerelleştirme ayarları
- Uygulama içi özel ayarlar

### 3.2 Otomatik Olarak Toplanan Veriler

#### Cihaz Bilgileri (Yalnızca Cihaz Üzerinde)
- Cihaz modeli
- İşletim sistemi versiyonu
- Uygulama versiyonu
- Uygulama kilitlemesi ve güvenlik ayarları

#### Teknik Loglar (Yalnızca Cihaz Üzerinde)
- Hata logları (çökmeler, teknik sorunlar)
- Uygulama performans bilgileri
- Kütüphane ve bağımlılık versiyonları

### 3.3 Üçüncü Taraf Entegrasyonları Aracılığıyla Toplanan Veriler

#### Google Gemini AI Entegrasyonu (İsteğe Bağlı)
Günlük analizi için Google Gemini AI kullanılması durumunda:
- **Veri Akışı:** Yalnızca seçilen günlük yazıları kullanıcının API anahtarı aracılığıyla Google sunucularına gönderilir
- **Veriler:** Seçilen günlük yazıları ve metin analizi için gerekli bağlam
- **Saklama:** Google'ın kendi politikalarına göre saklanır (bkz. Google Gizlilik Politikası)
- **Kontrol:** Tamamen isteğe bağlı olup, devre dışı bırakılabilir
- **İsteğe Bağlı Kullanıcı API Anahtarı:** Kullanıcı kendi Google API anahtarını sağlıyorsa, Google ile doğrudan iletişim kurulur

#### Apple HealthKit (iOS)
- Verileri paylaşmak için açık onay gerektirir
- Veriler cihaz üzerinde şifreli olarak saklanır
- Veriler tamamen kullanıcının kontrolü altındadır

#### Google Health Connect (Android)
- Verileri paylaşmak için açık onay gerektirir
- Veriler cihaz üzerinde şifreli olarak saklanır
- Veriler tamamen kullanıcının kontrolü altındadır

#### Supabase Cloud Sync (Opsiyonel, v1.0'da Mevcut)
Cloud sync, v1.0'dan itibaren opsiyonel olarak mevcuttur ve **varsayılan olarak kapalıdır**. Etkinleştirildiğinde:
- Tamamen isteğe bağlıdır; istediğiniz zaman kapatabilirsiniz
- Kullanıcı açık onayı gerekir (Ayarlar → Yedekleme & Senkron)
- Veriler cihazda şifrelenir, TLS/HTTPS üzerinden Supabase'e iletilir
- Supabase tarafında Row Level Security (RLS) ile yalnızca sahibi okuyabilir
- Senkronizasyon kapatıldığında, cihazdaki veriler silinmez; Supabase'deki veriler kullanıcı talebi üzerine silinir

## 4. Veri Şifreleme ve Güvenlik

### 4.1 Veritabanı Şifreleme

Tüm önemli veriler cihaz üzerinde **SQLCipher** (AES-256 şifreleme) kullanılarak şifrelenerek saklanır:

```
Şifreleme Standart: AES-256 bit
Uygulama: SQLCipher
Veri Türleri: Günlük yazıları, notlar, hedefler, sağlık verileri
Kontrol: Tamamen cihaz üzerinde, sunucu erişimi yok
```

### 4.2 Önbellek Şifreleme

Uygulama performansı için gerekli önbellek verileri **Hive** (AES-256 şifreleme) kullanılarak şifrelenerek saklanır:

```
Şifreleme Standart: AES-256 bit
Uygulama: Hive
Veri Türleri: Önbelleğe alınmış ayarlar, session bilgileri
Kontrol: Tamamen cihaz üzerinde
```

### 4.3 Cihaz Güvenliği

Maksimum güvenlik için:
- Cihazın kendi şifreleme mekanizmalarını (iOS Secure Enclave, Android Keystore) kullanır
- Açık kaynak kütüphaneleri kullanır (güvenlik incelemesine tabi)
- Düzenli güvenlik güncellemeleri yayımlanır

### 4.4 İletişim Güvenliği

Google Gemini API ile iletişim:
- TLS/SSL şifreleme kullanılır
- HTTPS protokolü ile iletişim kurulur
- İstek imzalanır ve doğrulanır

## 5. Veri Saklama ve Silme

### 5.1 Yerel Veri Saklama

- Veriler, kullanıcı tarafından silinene kadar cihaz üzerinde saklanır
- Silme işlemi kalıcı ve geri döndürülemez
- Uygulama kaldırıldığında tüm veriler otomatik olarak silinir

### 5.2 Supabase (Cloud) Sync Saklama

Cloud sinkronizasyonu etkinleştirilirse:
- Kullanıcı istediği zaman sinkronizasyonu devre dışı bırakabilir
- Devre dışı bırakıldığında, yeni veriler sunucuda saklanmaz
- Önceden senkronize edilen veriler silinmesi için talep edilebilir

### 5.3 Google Gemini AI Saklama

- Analiz sonrası, kendi politikalarına göre saklanır
- Google'ın kendi Gizlilik Politikası'na bakınız: https://policies.google.com/privacy
- Kullanıcı, özel bir talep ile silmesini isteyebilir

## 6. Üçüncü Taraf Hizmetleri ve Veri Paylaşımı

### 6.1 Veri Paylaşılmayan Hizmetler

LifeOS **hiçbir** aşağıdaki hizmetle veri paylaşmaz:
- Reklam ağları (hiçbir raf ve izleme yok)
- Analitik hizmetleri (Google Analytics, Firebase Analytics, vb.)
- Sosyal medya platformları
- Pazarlama ve CRM platformları
- Veri brokerları

### 6.2 Veri Paylaşılan Hizmetler

#### Google Gemini AI
- **Ne:** Günlük yazıları analiz etmek için seçilen metinler
- **Nasıl:** Kullanıcının API anahtarı aracılığıyla
- **Ne Zaman:** Kullanıcı "Analiz" seçeneğini tıklattığında
- **Neden:** Gelişmiş metin analizi ve içgörü sağlamak
- **Kontrol:** Tamamen isteğe bağlı, devre dışı bırakılabilir
- **Gizlilik:** Google'ın Gizlilik Politikası'na tabiidir

#### Apple HealthKit
- **Ne:** Seçilen sağlık verileri (kalp atışı, adım sayısı, uyku, vb.)
- **Nasıl:** Sistem API'si aracılığıyla (kullanıcı izni gerekir)
- **Neden:** Sağlık ve fitness takibini entegre etmek
- **Kontrol:** Tamamen kullanıcının kontrolü altında (iOS Ayarları)
- **Gizlilik:** Apple'ın Gizlilik Politikası'na tabiidir

#### Google Health Connect
- **Ne:** Seçilen sağlık verileri (Android için)
- **Nasıl:** Sistem API'si aracılığıyla (kullanıcı izni gerekir)
- **Neden:** Sağlık ve fitness takibini entegre etmek
- **Kontrol:** Tamamen kullanıcının kontrolü altında (Android Ayarları)
- **Gizlilik:** Google'ın Gizlilik Politikası'na tabiidir

### 6.3 Potansiyel Veri Paylaşımı

Aşağıdaki hallerde veriler paylaşılabilir:

#### Yasal Zorunluluk
- Mahkeme kararına veya hukuki talebe uyarak
- Cumhuriyet Savcılığı veya polis tarafından talep
- Burada işletmeci yükümlülüğe göre davranır

#### Güvenlik ve Koruma
- İşletmeci veya başkalarının haklarını korumak için
- Sistem güvenliğini sağlamak için
- Hile veya kötüye kullanımı önlemek için

## 7. Kullanıcı Hakları

### 7.1 Bileme Hakkı (Erişim)
Kullanıcı, cihazında saklanan kişisel verilerine istediği zaman erişebilir. Veriler cihazda mevcuttur ve doğrudan görüntülenebilir.

### 7.2 Düzeltme Hakkı
Kullanıcı, kişisel verilerini düzeltebilir veya güncelleyebilir.

### 7.3 Silme Hakkı
Kullanıcı, verilerini tamamen silebilir. Silme işlemi kalıcı ve geri döndürülemez.

### 7.4 Verinin Taşınabilirliği
Kullanıcı, cihazındaki verileri dışa aktarabilir (uygulamada sağlanan dışa aktarma özelliğini kullanarak).

### 7.5 İtiraz Hakkı
Belirli veri işleme uygulamalarına karşı itiraz etme hakkı vardır. Örneğin, Gemini AI kullanımından vazgeçebilir.

### 7.6 Otomatik Karar Almama Hakkı
Uygulamada otomatik karar alma sistemleri yoktur. Tüm önemli işlevler kullanıcı kontrolü altındadır.

## 8. Türkiye Kişisel Verileri Koruma Kanunu (KVKK) Uyumluluğu

LifeOS, Türkiye Cumhuriyet Hükümeti tarafından yayımlanan Kişisel Verileri Koruma Kanunu (KVKK, 6698 sayılı kanun) ile uyumludur.

### 8.1 KVKK İlkeleri

#### Hukuka Uygunluk ve Dürüstlük
- Veriler, hukuk kurallarına ve dürüstlük ilkelerine uygun şekilde işlenir
- Kullanıcı açık onayı olmadan hiçbir veri toplanmaz

#### Amaç Sınırlaması
- Veriler yalnızca belirtilen amaçlar için kullanılır
- Uygulamanın işlevselliği için gerekli veriler dışında başka amaçlar için kullanılmaz

#### Veri Minimizasyonu
- Yalnızca gerekli olan veriler toplanır
- Amaç için gerekli olmayan veriler toplanmaz

#### Doğruluk ve Güncelleme
- Veriler doğru ve güncel tutulur
- Kullanıcı, verilerini güncelleme hakkına sahiptir

#### Depolamada Sınırlama
- Veriler, amaç için gerekli olan süre kadar saklanır
- Amaç sona erdikten sonra, veriler silinir

#### Bütünlük ve Gizlilik
- Veriler, yetkisiz erişim ve işlemden korunur
- AES-256 şifreleme ve endüstri standardı güvenlik uygulamaları kullanılır

#### Hesap Verilebilirlik
- İşletmeci, bu Gizlilik Politikası'nda açıklanan şekilde sorumludur
- Düzenli güvenlik incelemeleri yapılır

### 8.2 Aydınlatma ve Rızanın Alınması

- Veriler toplanmadan önce, kullanıcı bilgilendirilir
- Aydınlatma, uygulama kullanım koşullarında ve bu Gizlilik Politikası'nda yapılır
- Hassas veriler (sağlık verileri) için açık rıza alınır

### 8.3 Veri Sorumlusu

**Veri Sorumlusu:** Mustafa Kaan Koçak
**İletişim Adresi:** kocakmkaan@gmail.com

Verileriniz, işletmeci tarafından işlenir ve korunur.

## 9. Uluslararası Veri Transferleri

Uygulama yerel olarak çalışır ve veriler cihaz üzerinde saklanır. Ancak, isteğe bağlı Google Gemini AI kullanım durumunda:

- Veriler, Google sunucularına (ABD veya diğer ülkelerde) transferlenebilir
- Transfer, endüstri standardı şifreleme ile yapılır
- Kullanıcı, Gemini AI'yi devre dışı bırakarak bu transferi engelleme hakkına sahiptir

## 10. Çocuklar ve Gizlilik

LifeOS, 13 yaşın altındaki çocuklara yönelik değildir. Eğer:
- 13 yaşın altında bir çocuğun verilerine erişimimiz varsa
- Çocuğun ebeveynleri veya velileri buna karşı çıkarsa

Veriler derhal silinecektir. Lütfen kocakmkaan@gmail.com ile iletişim kurun.

## 11. Gizlilik Politikası'nın Güncellenmesi

Bu Gizlilik Politikası, mevzuata uyum ve uygulamada yapılan değişikliklere göre güncellenebilir.

- **Önemli Değişiklikler:** Uygulamada bildirim gösterilecek
- **Küçük Değişiklikler:** Doğrudan bu sayfada yayımlanır
- **Güncellenme Tarihi:** "Son Güncelleme" başlığında gösterilir

Uygulamayı kullanmaya devam etmek, güncellenen Gizlilik Politikası'nı kabul etmek anlamına gelir.

## 12. Bağımsız Danışmanlık

Eğer Gizlilik Politikası'nın hukuki uygulanması hakkında endişeleriniz varsa, Türk Kişisel Verileri Koruma Kurulu (KVKK) ile iletişim kurabilirsiniz:

**Kişisel Verileri Koruma Kurumu**
Web Sitesi: https://www.kvkk.gov.tr/
İletişim: https://www.kvkk.gov.tr/Genel/BizeUlasin

## 13. İletişim ve Sorular

Bu Gizlilik Politikası hakkında sorularınız, endişeleriniz veya talep ve şikayetleriniz varsa, lütfen iletişim kurun:

**İletişim Bilgileri**

- **Geliştirici:** Mustafa Kaan Koçak
- **E-posta:** kocakmkaan@gmail.com
- **Uygulama Adı:** LifeOS
- **Platform:** iOS, Android

Lütfen e-postanızda:
- Konunuzu açık ve net şekilde belirtin
- Gerekirse, ilgili tarih ve saatleri belirtin
- İlgili ekinleri ekleyin

En kısa sürede (genellikle 7 iş günü içinde) yanıtlanacaktır.

---

**Politika Türkçe'ye Özeltir Yazılmıştır ve Türk Hukuku Uyarınca Hazırlanmıştır.**

Bu belge, LifeOS uygulaması için yasal koruma sağlamak amacıyla hazırlanmıştır. Son güncelleme: 5 Nisan 2026
