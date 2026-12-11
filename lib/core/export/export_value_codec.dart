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
    r'(secret|password|passphrase|private_?key|api_?key|access_?token|'
    r'refresh_?token|encryption_?key|cipher_?key)',
    caseSensitive: false,
  );

  int unserializable = 0;
  int redacted = 0;

  bool isSensitiveKey(Object? key) =>
      key != null && sensitiveKey.hasMatch(key.toString());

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
    try {
      // Hive tipleri (üretilmiş ya da elle yazılmış) `toJson` sunar.
      return encode((value as dynamic).toJson(), depth: depth + 1);
    } on NoSuchMethodError {
      unserializable++;
      return {r'$unserializable': value.runtimeType.toString()};
    }
  }
}
