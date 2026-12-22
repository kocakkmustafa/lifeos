import 'dart:convert';
import 'dart:math';

import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// K6-A — salt-okunur MCP, token taşıyan anahtar (tasarım §11).
///
/// Kullanıcı seçtiği kategorilerin özetini kendi AI istemcisine açar. Özet
/// cihazda kurulur, cihazda üretilen 256-bit anahtarla şifrelenir; sunucuya
/// yalnız şifreli zarf, `tokenId`, kategori listesi ve anahtarın SHA-256'sı
/// gider. Token (`lmcp_<tokenId>.<anahtar>`) ekranda bir kez gösterilir.
/// Mentör hafızası ve ham günlük metni özete hiçbir yolda girmez.
enum McpCategory { health, finance, relationships, education, life }

/// K3 hassas kategorileri; mentör hafızasında kapalıysa MCP'de de seçilemez.
const Map<McpCategory, String> kMcpSensitiveKey = {
  McpCategory.health: 'health',
  McpCategory.finance: 'finance',
  McpCategory.relationships: 'relationships',
};

/// Hiçbir kategoride özete girmeyen metrikler. Döngü ekranı "cihazından hiç
/// çıkmaz" der (`brainCycleOptInPrivacy`); sağlık seçilse de paylaşılmaz.
const Set<String> kMcpNeverShared = {'cycle_phase'};

/// Seçilebilir kategoriler: hassas olanlar yalnız K3'te açıksa.
Set<McpCategory> allowedMcpCategories(Set<String> enabledSensitive) => {
  for (final c in McpCategory.values)
    if (!kMcpSensitiveKey.containsKey(c) ||
        enabledSensitive.contains(kMcpSensitiveKey[c]))
      c,
};

/// Metriğin MCP kategorisi; araç (vehicle) yaşam altında.
McpCategory? mcpCategoryOfDomain(LifeDomain? domain) => switch (domain) {
  LifeDomain.health => McpCategory.health,
  LifeDomain.finance => McpCategory.finance,
  LifeDomain.education => McpCategory.education,
  LifeDomain.life || LifeDomain.vehicle => McpCategory.life,
  null => null,
};

const List<int> kMcpDurationDays = [7, 30, 90];
const int kMcpSnapshotDays = 90;
const String kMcpTokenPrefix = 'lmcp_';

/// Token sırrı: 128-bit kimlik (hex) + 256-bit anahtar. Uygulama anahtarı
/// yalnız özet yenilemek için güvenli depoda tutar; token metnini saklamaz.
class McpTokenSecret {
  McpTokenSecret(this.tokenId, List<int> key) : key = List.unmodifiable(key) {
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(tokenId) || key.length != 32) {
      throw ArgumentError('invalid MCP token secret');
    }
  }

  final String tokenId;
  final List<int> key;

  factory McpTokenSecret.generate([Random? random]) {
    final r = random ?? Random.secure();
    String hex(int n) => List.generate(
      n,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return McpTokenSecret(hex(16), List.generate(32, (_) => r.nextInt(256)));
  }

  /// `lmcp_<tokenId>.<base64url(anahtar), dolgusuz>`
  String get token =>
      '$kMcpTokenPrefix$tokenId.${base64Url.encode(key).replaceAll('=', '')}';

  static McpTokenSecret? parse(String token) {
    final m = RegExp(
      r'^lmcp_([0-9a-f]{32})\.([A-Za-z0-9_-]{43})$',
    ).firstMatch(token.trim());
    if (m == null) return null;
    try {
      return McpTokenSecret(m.group(1)!, base64Url.decode('${m.group(2)!}='));
    } on FormatException {
      return null;
    }
  }
}

/// Cihazdaki token kaydı (sır içermez).
class McpTokenRecord {
  const McpTokenRecord({
    required this.tokenId,
    required this.label,
    required this.categories,
    required this.createdAt,
    required this.expiresAt,
    this.revokedAt,
  });

  final String tokenId;
  final String label;
  final Set<McpCategory> categories;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? revokedAt;

  bool isActive(DateTime now) => revokedAt == null && now.isBefore(expiresAt);

  McpTokenRecord revoked(DateTime at) => McpTokenRecord(
    tokenId: tokenId,
    label: label,
    categories: categories,
    createdAt: createdAt,
    expiresAt: expiresAt,
    revokedAt: at,
  );

  /// K3'te kapatılan kategori açık tokenlardan o an düşer (tasarım §11).
  Set<McpCategory> effectiveCategories(Set<String> enabledSensitive) =>
      categories.intersection(allowedMcpCategories(enabledSensitive));

  Map<String, Object?> toJson() => {
    'tokenId': tokenId,
    'label': label,
    'categories': [for (final c in categories) c.name]..sort(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'revokedAt': revokedAt?.toUtc().toIso8601String(),
  };

  static McpTokenRecord fromJson(Map<String, Object?> j) => McpTokenRecord(
    tokenId: j['tokenId']! as String,
    label: j['label']! as String,
    categories: {
      for (final n in (j['categories']! as List).cast<String>())
        McpCategory.values.byName(n),
    },
    createdAt: DateTime.parse(j['createdAt']! as String),
    expiresAt: DateTime.parse(j['expiresAt']! as String),
    revokedAt: j['revokedAt'] == null
        ? null
        : DateTime.parse(j['revokedAt']! as String),
  );
}

/// Seçili kategorilerin özeti: son [kMcpSnapshotDays] gün, metrik başına
/// günlük değerler ve yalnız kapsam içindeki metrikleri bağlayan içgörüler
/// (n, r, gecikme). Kapsam dışı metrik, mentör hafızası ve metin girmez.
Map<String, Object?> buildMcpSnapshot({
  required Set<McpCategory> categories,
  required Map<String, Map<String, double>> byKindDay,
  required Map<String, LifeDomain> domains,
  required Map<String, String> labels,
  required List<CrossMetricInsight> insights,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final first = today.subtract(const Duration(days: kMcpSnapshotDays - 1));
  String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final from = key(first);
  final to = key(today);

  final inScope = <String>{};
  final metrics = <String, Object?>{};
  for (final kind in byKindDay.keys.toList()..sort()) {
    final category = mcpCategoryOfDomain(domains[kind]);
    if (category == null || !categories.contains(category)) continue;
    if (kMcpNeverShared.contains(kind)) continue;
    final days = <String, double>{
      for (final e in byKindDay[kind]!.entries)
        if (e.key.compareTo(from) >= 0 && e.key.compareTo(to) <= 0)
          e.key: e.value,
    };
    if (days.isEmpty) continue;
    inScope.add(kind);
    metrics[kind] = {
      'category': category.name,
      'label': labels[kind] ?? kind,
      'days': Map.fromEntries(
        days.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      ),
    };
  }

  return {
    'version': 1,
    'generatedAt': now.toUtc().toIso8601String(),
    'from': from,
    'to': to,
    'categories': [for (final c in categories) c.name]..sort(),
    'metrics': metrics,
    'insights': [
      for (final i in insights)
        if (inScope.contains(i.metricA) && inScope.contains(i.metricB))
          {
            'a': i.metricA,
            'b': i.metricB,
            'r': double.parse(i.r.toStringAsFixed(3)),
            'n': i.n,
            'lagDays': i.lagDays,
          },
    ],
  };
}
