/// LIFE-142: şifreli yerel veri diskte VAR ama onu açan anahtar güvenli depoda
/// HİÇ YOK (örn. telefon değişimi: dosyalar yedekle geldi, anahtarlık gelmedi).
///
/// Bu bir "hata" değil bir KARAR: o durumda yeni anahtar üretmek ve kalıcı
/// yazmak, eski verinin açılmasını (anahtar sonradan geri gelse bile) imkânsız
/// kılar ve aynı açılışta kutuları yanlış anahtarla açtırır. Çağıranlar bu
/// istisnayı görünce yeni anahtar ÜRETMEZ, şifreli depoya DOKUNMAZ; kurtarma
/// ekranı kullanıcıya dürüst metni gösterir.
///
/// "Okuma hatası" (örn. kilitli iOS'ta PlatformException) bu istisna DEĞİLDİR:
/// onlar kendi tipleriyle (`HiveKeyUnavailableException`, platform hatası)
/// yayılır; burada yalnız okuma BAŞARIYLA yapılıp "yok" döndüğünde fırlatılır.
class LocalDataKeyMissingException implements Exception {
  const LocalDataKeyMissingException(this.store);

  /// Hangi depo: `sqlcipher` ya da `hive` (yalnız teşhis; kullanıcıya gösterilmez).
  final String store;

  @override
  String toString() => 'LocalDataKeyMissingException: $store';
}
