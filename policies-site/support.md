---
layout: default
title: Destek — LifeOS
description: LifeOS için yardım, hata bildirimi, özellik önerisi ve iletişim.
permalink: /support.html
---

# Destek

LifeOS hakkında soru, hata bildirimi, özellik önerisi veya destek talebi için doğru adrestesiniz.

## En Hızlı Yardım

| Konu | Yöntem |
|------|--------|
| Hata bildirimi | E-posta: [kocakmkaan@gmail.com](mailto:kocakmkaan@gmail.com) |
| Özellik önerisi | E-posta veya GitHub Issues |
| Hesap / abonelik | E-posta |
| KVKK / veri silme talebi | E-posta — başlığa "KVKK Talebi" yazınız |
| Acil güvenlik konuları | E-posta — başlığa "GÜVENLİK" yazınız |

**Tipik yanıt süresi:** 7 iş günü içinde (genellikle 48 saatten kısa).

## Sıkça Sorulan Sorular

### Verilerim güvende mi?

Evet. Tüm önemli veriler cihazınızda **AES-256** ile şifrelenir (SQLCipher + Hive). Cloud Sync opsiyoneldir; etkinleştirilirse Supabase üzerinde Row Level Security (RLS) ile yalnızca sizin hesabınız erişebilir. Daha fazla detay için [Gizlilik Politikası](/privacy.html) sayfasına bakın.

### AI özellikleri verilerimi nereye gönderiyor?

Yalnızca siz "AI ile analiz et" dediğinizde, ilgili metin Google Gemini API'sine gönderilir. Gönderim TLS şifreli, kullanıcı kontrolündedir ve Ayarlar → AI'dan tamamen kapatılabilir.

### Aboneliğim ne zaman başlıyor?

LifeOS v1.0 sürümünde **tüm özellikler ücretsizdir**. Premium tier ileride (v1.1+) eklendiğinde, mevcut kullanıcılar için geçiş şartları açıkça duyurulur ve hiçbir özellik geriye dönük olarak kilitlenmez.

### Verilerimi nasıl dışa aktarırım?

Ayarlar → Veri & Yedekleme → Dışa Aktar. CSV, JSON ve PDF formatlarında dışa aktarım desteklenir. Cihaz değiştirirken bu yedeklerinizi içe aktarabilirsiniz.

### Verilerimi nasıl silerim?

İki yol vardır:

1. **Cihazdan silme:** Ayarlar → Veri & Yedekleme → Tüm Verileri Sil. Bu işlem geri alınamaz.
2. **Cloud Sync verileri (etkinse):** Ayarlar → Yedekleme & Senkron → Hesabımı Sil veya doğrudan e-posta ile talep edin.

KVKK kapsamında 30 gün içinde tüm verileri sileriz.

### Hangi cihazlarda çalışır?

- **iOS:** 14.0 ve sonrası (iPhone, iPad)
- **Android:** Android 8.0 (API 26) ve sonrası — Health Connect için Android 14+ önerilir
- **macOS:** 12.0 ve sonrası (yakında)

### Çevrim dışı çalışır mı?

Evet. LifeOS varsayılan olarak çevrim dışı çalışır. Yalnızca AI analizi (opsiyonel) ve Cloud Sync (opsiyonel) için internet gerekir.

## Bir Hata mı Buldunuz?

E-posta atarken aşağıdakileri eklemeniz, sorunu çözmemizi hızlandırır:

- **Cihaz modeli ve OS sürümü:** (örn. iPhone 14, iOS 17.5)
- **Uygulama sürümü:** (Ayarlar → Hakkında)
- **Adımlar:** Hatayı yeniden üretmek için ne yaptığınız
- **Beklenen / gerçekleşen davranış**
- **Ekran görüntüsü veya ekran kaydı** (varsa)
- **Tarih ve saat:** Hata oluştuğu zaman

## Topluluk

LifeOS, açık kaynak ilkelerine saygılı, bağımsız bir geliştiricinin (Mustafa Kaan Koçak) projesidir. Geri bildirimleriniz doğrudan ürüne yansır.

Teşekkürler. 🙏
