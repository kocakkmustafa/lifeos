import 'dart:convert';
import 'dart:typed_data';

/// YENİ-59 · Hive/Drift değerlerini JSON'a çevirir (okunabilir tam dışa aktarım).
///
/// - Map ise olduğu gibi (anahtarlar dizgeye), liste ise eleman eleman.
/// - `DateTime` → UTC ISO-8601; `Uint8List` → `{"$blob_base64": ...}`;
///   sonlu olmayan sayı → dizge (JSON'da geçersiz olduğu için).
/// - Hive tipi ise `toJson()` çağrılır; `toJson`u olmayan tip sessizce
///   düşürülmez: `{"$unserializable": "<Tip>"}` yazılır ve [unserializable]
///   sayacı artar (manifestte görünür).
/// - Sır niteliğindeki ANAHTAR adlı girdiler (ör. `api_key`, `password`)
///   yazılmaz; [redacted] sayacı artar. Kutular zaten sır kutularını dışlar;
///   bu, ana/meta kutuya karışmış bir sırra karşı ikinci savunmadır.
class ExportValueCodec {
  ExportValueCodec();

  static final RegExp sensitiveKey = RegExp(
    r'(secret|password|passwd|passcode|passphrase|private_?key|api_?key|access_?token|'
    r'refresh_?token|encryption_?key|cipher_?key)',
    caseSensitive: false,
  );

  /// Ek sır adları: `token`, `secret`, `credential`, `bearer`, `jwt`,
  /// `auth_token`, `private_key`. Düz alt dizge eşleşmesi masum adları da
  /// yakalar (ör. `pinned` içindeki "pin", `bearing` içindeki "bear");
  /// bu yüzden ad camelCase → snake_case'e çevrilip SÖZCÜK olarak aranır:
  /// ad bu sözcüklerden biriyse ya da `_` ile ayrılmış parçası ise (`authToken`,
  /// `id_token`, `tokens`) eşleşir; `pinned`, `bearing`, `jwtx` eşleşmez.
  /// `*_token_count` gibi sayaçlar da süzülür: fazla süzmek sızdırmaktan ucuzdur.
  static final RegExp sensitiveWord = RegExp(
    r'(^|[^a-z0-9])(token|secret|credential|bearer|jwt|auth_token|private_key|'
    r'authorization|pin|otp|cvv|pwd|cookie)s?'
    r'($|[^a-z0-9])',
  );

  static final RegExp _camelBoundary = RegExp(r'([a-z0-9])([A-Z])');

  /// Bitişik büyük harf öbeği: `userJWTToken` → `user_JWT_Token`.
  static final RegExp _acronymBoundary = RegExp(r'([A-Z]+)([A-Z][a-z])');

  int unserializable = 0;
  int redacted = 0;

  bool isSensitiveKey(Object? key) {
    if (key == null) return false;
    final raw = key.toString();
    if (sensitiveKey.hasMatch(raw)) return true;
    final snake = raw
        .replaceAllMapped(_camelBoundary, (m) => '${m[1]}_${m[2]}')
        .replaceAllMapped(_acronymBoundary, (m) => '${m[1]}_${m[2]}')
        .toLowerCase();
    return sensitiveKey.hasMatch(snake) || sensitiveWord.hasMatch(snake);
  }

  Object? encode(Object? value, {int depth = 0}) {
    if (depth > 64) {
      unserializable++;
      return const {r'$unserializable': 'too_deep'};
    }
    if (value == null || value is bool || value is int || value is String) {
      return value;
    }
    if (value is double) return value.isFinite ? value : value.toString();
    if (value is DateTime) return value.toUtc().toIso8601String();
    if (value is Uint8List) return {r'$blob_base64': base64Encode(value)};
    if (value is Enum) return value.name;
    if (value is Map) {
      final out = <String, Object?>{};
      for (final e in value.entries) {
        if (isSensitiveKey(e.key)) {
          redacted++;
          continue;
        }
        out[e.key.toString()] = encode(e.value, depth: depth + 1);
      }
      return out;
    }
    if (value is Iterable) {
      return [for (final v in value) encode(v, depth: depth + 1)];
    }
    final Object? json;
    try {
      // Hive tipleri (üretilmiş ya da elle yazılmış) `toJson` sunar.
      json = (value as dynamic).toJson();
    } on NoSuchMethodError {
      unserializable++;
      return {r'$unserializable': value.runtimeType.toString()};
    } catch (e) {
      // `toJson` içinde başka bir hata: tüm döküm çökmez, değer işaretlenir.
      // Yalnız hata TİPİ yazılır (mesaj veri sızdırabilir).
      unserializable++;
      return {
        r'$unserializable': value.runtimeType.toString(),
        'error': e.runtimeType.toString(),
      };
    }
    return encode(json, depth: depth + 1);
  }
}
