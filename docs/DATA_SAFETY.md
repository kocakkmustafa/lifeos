# Data Safety — Google Play Beyanı Rehberi

> Bu dosya Google Play Console Data Safety formu doldurulurken referans olarak kullanılır.

## Genel Bilgi

- Uygulama veri topluyor mu? **Evet** (cihaz üzerinde)
- Veri şifreleniyor mu? **Evet** (SQLCipher)
- Kullanıcı veri silme talebinde bulunabiliyor mu? **Evet** (Ayarlar > Hesabı Sil)

## Toplanan Veri Tipleri

### Sağlık ve Fitness
| Veri | Amaç | Paylaşılıyor mu? | Zorunlu mu? |
|------|-------|-------------------|-------------|
| Sağlık bilgileri (uyku, egzersiz, beslenme) | Uygulama işlevselliği | Hayır | Opsiyonel |
| Fitness bilgileri (adım, kalori) | Uygulama işlevselliği | Hayır | Opsiyonel |

### Finansal Bilgiler
| Veri | Amaç | Paylaşılıyor mu? | Zorunlu mu? |
|------|-------|-------------------|-------------|
| Finansal işlemler (gelir/gider) | Uygulama işlevselliği | Hayır | Opsiyonel |

### Kişisel Bilgiler
| Veri | Amaç | Paylaşılıyor mu? | Zorunlu mu? |
|------|-------|-------------------|-------------|
| Ad (profil) | Uygulama kişiselleştirme | Hayır | Opsiyonel |

### Uygulama Etkinliği
| Veri | Amaç | Paylaşılıyor mu? | Zorunlu mu? |
|------|-------|-------------------|-------------|
| Uygulama etkileşimleri | Uygulama işlevselliği | Hayır | Opsiyonel |

### Konum
| Veri | Amaç | Paylaşılıyor mu? | Zorunlu mu? |
|------|-------|-------------------|-------------|
| Yaklaşık konum | Hava durumu (opsiyonel) | OpenWeatherMap'e | Opsiyonel |

## Veri İşleme

- **Paylaşma:** Reklam veya pazarlama amacıyla veri paylaşımı YOKTUR
- **Şifreleme:** Tüm yerel veri SQLCipher ile şifrelenir
- **Silme:** Kullanıcı istediği zaman tüm verilerini silebilir
- **Hesap gerekli mi:** Hayır — uygulama hesap oluşturmadan çalışır
