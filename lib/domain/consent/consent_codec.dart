import 'dart:convert';

import 'package:lifeos/domain/consent/consent.dart';

/// [ConsentSnapshot] ⇄ tek JSON metni (şifreli kutuya yazılır).
///
/// Okuma kapalı-başarısızdır: bozuk, eksik ya da bilinmeyen sürümde kayıt
/// "izin yok" demektir; tahmin edilmez. Bozuk TEK satır yalnız o izni düşürür.
abstract final class ConsentCodec {
  static const schema = 1;

  static String encode(ConsentSnapshot snapshot) => jsonEncode({
    'v': schema,
    'entries': [
      for (final e in snapshot.entries)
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
    if (root is! Map<String, dynamic> || root['v'] != schema) {
      return ConsentSnapshot.empty;
    }
    final list = root['entries'];
    if (list is! List) return ConsentSnapshot.empty;
    final out = <ConsentEntry>[];
    for (final item in list) {
      final e = _entry(item);
      if (e != null) out.add(e);
    }
    return ConsentSnapshot(out);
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
