# Gizlilik Politikasi — LifeOS

**Yururluk Tarihi:** [TARIH]
**Son Guncelleme:** [TARIH]

## 1. Giris

LifeOS ("Uygulama"), kullanicilarin kisisel yasam verilerini takip etmelerine yardimci olan bir mobil uygulamadir. Bu Gizlilik Politikasi, verilerinizin nasil toplandigi, kullanildigi ve korundugunun aciklar.

**Gelistirici:** [AD SOYAD]
**Iletisim:** [EMAIL]

## 2. Toplanan Veriler

LifeOS **local-first** mimarisi kullanir. Verileriniz oncelikli olarak cihazinizda saklanir.

| Veri Kategorisi | Ornekler | Saklama Yeri |
|-----------------|----------|--------------|
| Saglik verileri | Uyku, egzersiz, beslenme, hidrasyon, vucut olcumleri | Cihaz (sifreli SQLite) |
| Finansal veriler | Gelir/gider, butce, yatirim | Cihaz (sifreli SQLite) |
| Egitim verileri | Okuma, kurs, pomodoro, flashcard | Cihaz (sifreli SQLite) |
| Aliskanlik verileri | Gunluk aliskanliklar, hedefler | Cihaz (sifreli SQLite) |
| Ruhsal veriler | Ruh hali, sukran, nefes egzersizi | Cihaz (sifreli SQLite) |
| Gunluk kayitlari | Metin bazli gunluk yazilar | Cihaz (sifreli SQLite) |
| AI sohbet gecmisi | Yapay zeka kocuyla konusmalar | Cihaz (sifreli SQLite) |

## 3. Verilerin Kullanimi

Verileriniz yalnizca su amaclarla kullanilir:
- Kisisel yasam istatistiklerinizi gostermek
- AI destekli icegorular sunmak (cihaz uzerinde islem)
- Korelasyon ve trend analizleri yapmak

## 4. Ucuncu Taraf Paylasimi

LifeOS verilerinizi **hicbir ucuncu tarafla paylasmaz**. Tum AI islemleri cihaz uzerinde (on-device) gerceklesir.

Kullanilan ucuncu taraf hizmetleri:
- **OpenWeatherMap** (opsiyonel): Yalnizca hava durumu sorgulari icin konum verisi gonderilir
- **RevenueCat** (opsiyonel): Premium abonelik yonetimi icin anonim kullanici ID'si

## 5. Veri Guvenligi

- Veritabani SQLCipher ile sifrelenir
- Hassas veriler Flutter Secure Storage'da saklanir
- API anahtarlari obfuscate edilir
- Tum ag iletisimi HTTPS uzerinden gerceklesir

## 6. Kullanici Haklari

KVKK, GDPR ve CCPA kapsaminda su haklariniz vardir:
- **Erisim hakki:** Verilerinizi JSON olarak indirme
- **Silme hakki:** Ayarlar > Hesabi Sil ile tum verilerinizi kalici olarak silebilirsiniz
- **Tasima hakki:** Verilerinizi JSON export ile disari aktarabilirsiniz
- **Itiraz hakki:** [EMAIL] adresine yazabilirsiniz

## 7. Cocuklarin Gizliligi

LifeOS 13 yas alti cocuklara yonelik degildir ve bilerek cocuklardan veri toplamaz.

## 8. Degisiklikler

Bu politikada yapilacak degisiklikler uygulama icinde bildirilir. Kullanmaya devam etmeniz, degisiklikleri kabul ettiginiz anlamina gelir.

## 9. Iletisim

Sorulariniz icin: [EMAIL]
