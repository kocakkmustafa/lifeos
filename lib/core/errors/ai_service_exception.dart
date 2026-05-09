/// AI servisleri (Gemini, Smart Memory, AiParse) için kullanıcıya
/// dönebilecek hata tipi.
///
/// `toString()` kullanıcıya okunabilir formatta döner — UI bunu doğrudan
/// gösterebilir. Ham `response.body` / stack trace gibi iç detayları
/// ASLA buraya koyma; bunlar logger'a gitmeli.
class AiServiceException implements Exception {
  final String message;

  const AiServiceException(this.message);

  @override
  String toString() => message;
}
