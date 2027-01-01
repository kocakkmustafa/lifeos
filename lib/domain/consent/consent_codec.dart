import 'dart:convert';

import 'package:lifeos/domain/consent/consent.dart';

/// [ConsentSnapshot] ⇄ tek JSON metni (şifreli kutuya yazılır).
///
/// Okuma kapalı-başarısızdır: bozuk, eksik ya da bilinmeyen sürümde kayıt
/// "izin yok" demektir; tahmin edilmez. Bozuk TEK satır yalnız o izni düşürür.
abstract final class ConsentCodec {
  /// Güncel şema (LIFE-224): `log` = olay günlüğü (eskiden yeniye).
  static const schema = 2;

  /// Eski şema: izin başına tek `entries` satırı. Okunur (her satır bir olay
  /// sayılır), bir sonraki yazımda v2'ye çevrilir. Eski uygulama v2'yi okursa
  /// `v` tanımadığından kayıt "izin yok" olur (kapalı-başarısız).
  static const legacySchema = 1;

  static String encode(ConsentSnapshot snapshot) => jsonEncode({
    'v': schema,
    'log': [
      for (final e in snapshot.log)
        {
          'p': e.purpose.wire,
          'granted': e.granted,
          'text': e.textVersion,
          'scope': e.scopeVersion,
          'at': e.decidedAt.toIso8601String(),
          'src': e.source,
          if (e.accountId != null) 'acct': e.accountId,
          if (e.aiScope.isNotEmpty)
            'ai': [
              for (final c in AiDataClass.values)
                if (e.aiScope.contains(c)) c.wire,
            ],
        },
    ],
  });

  static ConsentSnapshot decode(Object? raw) {
    if (raw is! String || raw.isEmpty) return ConsentSnapshot.empty;
    final Object? root;
    try {
      root = jsonDecode(raw);
    } catch (_) {
      return ConsentSnapshot.empty;
    }
    if (root is! Map<String, dynamic>) return ConsentSnapshot.empty;
    final version = root['v'];
    if (version != schema && version != legacySchema) {
      return ConsentSnapshot.empty;
    }
    final list = root[version == schema ? 'log' : 'entries'];
    if (list is! List) return ConsentSnapshot.empty;
    final out = <ConsentEntry>[];
    for (final item in list) {
      final e = _entry(item);
      if (e != null) {
        out.add(e);
      } else if (version == schema) {
        // v2 günlükte çözülemeyen TEK satır bile bütün kaydı geçersiz kılar
        // (kapalı-başarısız): atılan bir geri çekme satırı eski verilmeyi
        // "son olay" yapıp izni yeniden AÇAR. Ham metin yazmadan önce yedeklenir
        // (`consent_store.dart`). v1'de her izin tek satırdı: düşen satır izni
        // kapatırdı, o yüzden orada satır atlanır.
        return ConsentSnapshot.empty;
      }
    }
    return ConsentSnapshot(out);
  }

  /// The record only when every row of it was read; null for any other form
  /// (broken, unknown version, one row that does not read). For whoever has to
  /// know that nothing was left out; permissions go through [decode].
  static ConsentSnapshot? decodeWhole(Object? raw) {
    if (raw is! String) return null;
    final Object? root;
    try {
      root = jsonDecode(raw);
    } catch (_) {
      return null;
    }
    if (root is! Map<String, dynamic>) return null;
    final list = switch (root['v']) {
      schema => root['log'],
      legacySchema => root['entries'],
      _ => null,
    };
    if (list is! List) return null;
    final entries = [for (final item in list) ?_entry(item)];
    return entries.length == list.length ? ConsentSnapshot(entries) : null;
  }

  static ConsentEntry? _entry(Object? item) {
    if (item is! Map<String, dynamic>) return null;
    final purpose = ConsentPurpose.fromWire(item['p']);
    final granted = item['granted'];
    final text = item['text'];
    final scope = item['scope'];
    final at = item['at'];
    final src = item['src'];
    final acct = item['acct'];
    if (purpose == null ||
        granted is! bool ||
        text is! String ||
        scope is! int ||
        at is! String ||
        src is! String ||
        (acct != null && acct is! String)) {
      return null;
    }
    final when = DateTime.tryParse(at);
    if (when == null) return null;
    final ai = <AiDataClass>{};
    final rawAi = item['ai'];
    if (rawAi != null) {
      if (rawAi is! List) return null;
      for (final w in rawAi) {
        final c = AiDataClass.values.where((c) => c.wire == w);
        if (c.isEmpty) return null;
        ai.add(c.first);
      }
    }
    return ConsentEntry(
      purpose: purpose,
      granted: granted,
      textVersion: text,
      scopeVersion: scope,
      decidedAt: when,
      source: src,
      accountId: acct as String?,
      aiScope: ai,
    );
  }
}
