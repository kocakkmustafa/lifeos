import 'dart:convert';
import 'dart:math';

import 'package:lifeos/domain/repositories/write/finance_write_repository.dart'
    show isFinanceImportTxId;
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

/// L2-175: whether the health area can be shared with an outside app at all.
/// Closed in the first version, also for values the person typed.
const bool kMcpHealthOpen = false;

/// L2-175: the areas an outside app can be offered; a closed one is not shown
/// and never in a scope.
Set<McpCategory> offeredMcpCategories({bool healthOpen = kMcpHealthOpen}) => {
  for (final c in McpCategory.values)
    if (healthOpen || c != McpCategory.health) c,
};

/// Seçilebilir kategoriler: hassas olanlar yalnız K3'te açıksa; kapalı alan
/// ([offeredMcpCategories]) hiçbir zaman.
Set<McpCategory> allowedMcpCategories(
  Set<String> enabledSensitive, {
  bool healthOpen = kMcpHealthOpen,
}) => {
  for (final c in offeredMcpCategories(healthOpen: healthOpen))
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

/// L2-175: the one area each shareable kind belongs to, whatever area its
/// cells name: a routine of the life area can hold a weight or a sleep value.
/// A kind that is not here does not go. The server holds the same list
/// (`KIND_AREA` in `supabase/functions/mcp/handler.ts`).
const Map<String, McpCategory> kMcpKindArea = {
  'spending': McpCategory.finance,
  'reading': McpCategory.education,
  'screen_time': McpCategory.life,
  'water': McpCategory.health,
  'sleep': McpCategory.health,
  'mood': McpCategory.health,
  'energy': McpCategory.health,
  'anxiety': McpCategory.health,
  'workout': McpCategory.health,
  'weight': McpCategory.health,
  'height': McpCategory.health,
  'calories': McpCategory.health,
  'caffeine': McpCategory.health,
  'meditation': McpCategory.health,
  'gratitude': McpCategory.health,
};

/// L2-167: the period of data the person chooses on the approval screen.
/// The access itself always ends [kMcpAccessMinutes] after the client fetched
/// its token; there is no long-lived key any more.
const List<int> kMcpPeriodDays = [7, 30, 90];

/// The narrowest of [kMcpPeriodDays].
const int kMcpNarrowestPeriodDays = 7;
const int kMcpSnapshotDays = 90;
const int kMcpAccessMinutes = 15;

/// What the app keeps of a grant at most: five minutes for the code, fifteen
/// for the token (the server refuses anything longer).
const Duration kMcpGrantLifetime = Duration(minutes: 20);
const String kMcpTokenPrefix = 'lmcp_';

/// L2-167: kinds that only a health platform (Apple Health, Health Connect)
/// gives; never in a summary, whatever their cells say.
const Set<String> kMcpPlatformOnlyKinds = {
  'steps',
  'heart_rate',
  'resting_heart_rate',
  'hrv',
  'blood_oxygen',
  'active_energy',
};

/// The ids a health platform source has in this app.
const Set<String> kMcpHealthPlatformSources = {
  'healthkit',
  'health_connect',
  'apple_health',
};

bool _fromHealthPlatform(Object? v) =>
    v is String && kMcpHealthPlatformSources.contains(v);

/// L2-175: the ways in through which the person gives a value themselves.
/// A cell that names any other source (a file of another app, a source added
/// later) is not shown to come from the person and stays out.
const Set<String> kMcpOwnSources = {
  'quick_capture',
  'mood_checkin',
  'routine',
  'z_report_review',
};

/// L2-175: the mark of a day value that holds an entry read from a source
/// (a health platform, a file), see `StoryDayCells`.
const String kCellHoldsImported = 'imported';

/// Whether [c] is not shown to be a value the person gave: only a daily value
/// they stated, through a way in that is known, counts as theirs.
bool _notFromPerson(Cell c) =>
    c.family != CellFamily.measurement ||
    c.provenance != Provenance.userStated ||
    !kMcpOwnSources.contains(c.data['source']) ||
    c.data[kCellHoldsImported] == true ||
    c.data['sourceId'] != null ||
    c.id.startsWith('src:') ||
    // A routine's kind is guessed from the words of its name, so a day of
    // another matter can stand under a kind the app has a word for.
    (c.data['source'] == 'routine' && kMcpKindArea.containsKey(c.kind)) ||
    (c.kind == 'spending' && !_everyAmountKnown(c));

/// L2-175: a day of spending is a sum. It is the person's own only when each
/// amount in it is known by the entry it came from: an amount added without
/// one (a file, a day from before the list was kept) cannot be told apart,
/// and one under the id of a file's movement is the file's, also after that
/// movement was deleted (`file:`).
bool _everyAmountKnown(Cell c) {
  final parts = c.data['contributions'];
  final base = c.data['base'];
  return parts is Map &&
      (base == null || base == 0) &&
      !parts.keys.any(
        (id) => '$id'.startsWith('file:') || isFinanceImportTxId('$id'),
      );
}

/// L2-167: the kinds whose source chain holds a health platform, so they give
/// no output at all. A cell counts when it names a platform source itself, or
/// when it was written by a routine that a platform completes. L2-175: so does
/// one that came from a file or any other source ([kMcpOwnSources]). A routine that
/// cannot be read any more counts too: what cannot be shown to come from the
/// person stays out. [routineFromHealth] answers true, false or null
/// (unknown).
Future<Set<String>> mcpPlatformHealthKinds(
  Iterable<Cell> cells,
  Future<bool?> Function(String routineId) routineFromHealth,
) async {
  final out = <String>{...kMcpPlatformOnlyKinds};
  final routines = <String, bool>{};
  for (final c in cells) {
    if (out.contains(c.kind)) continue;
    final d = c.data;
    if (d['healthSource'] != null ||
        _fromHealthPlatform(d['source']) ||
        _fromHealthPlatform(d['sourceId']) ||
        _notFromPerson(c)) {
      out.add(c.kind);
      continue;
    }
    final routineId = d['routineId'];
    if (routineId is String) {
      final platform = routines[routineId] ??=
          await routineFromHealth(routineId) ?? true;
      if (platform) out.add(c.kind);
    }
  }
  return out;
}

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
    this.ownerId,
    this.periodDays = kMcpNarrowestPeriodDays,
    this.revokePending = false,
  });

  /// L2-169: ended here ([revokedAt]) but the server has not taken the
  /// revocation yet (no connection). It is sent again for [ownerId] only.
  final bool revokePending;

  /// The period of data the person approved; a refresh never sends more.
  /// A record without one gets the narrowest period.
  final int periodDays;

  /// L2-167: the account that approved it; a record of another account is
  /// neither listed nor ended from this account.
  final String? ownerId;

  final String tokenId;
  final String label;
  final Set<McpCategory> categories;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? revokedAt;

  bool isActive(DateTime now) => revokedAt == null && now.isBefore(expiresAt);

  /// Ended here at [at]; [pending] until the server took it (L2-169).
  McpTokenRecord revoked(DateTime at, {bool pending = false}) => McpTokenRecord(
    tokenId: tokenId,
    label: label,
    categories: categories,
    createdAt: createdAt,
    expiresAt: expiresAt,
    revokedAt: at,
    ownerId: ownerId,
    periodDays: periodDays,
    revokePending: pending,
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
    if (ownerId != null) 'ownerId': ownerId,
    'periodDays': periodDays,
    if (revokePending) 'revokePending': true,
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
    ownerId: j['ownerId'] as String?,
    periodDays: kMcpPeriodDays.contains(j['periodDays'])
        ? j['periodDays']! as int
        : kMcpNarrowestPeriodDays,
    revokePending: j['revokePending'] == true && j['revokedAt'] != null,
  );
}

/// L2-175: the mark of a metric whose every value the person gave.
const String kMcpOriginPerson = 'person';

/// Seçili kategorilerin özeti: son [kMcpSnapshotDays] gün, metrik başına
/// günlük değerler ve yalnız kapsam içindeki metrikleri bağlayan içgörüler
/// (n, r, gecikme). Kapsam dışı metrik, mentör hafızası ve metin girmez.
/// A kind goes only with its word in [labels] (see `mcpKindWords`).
Map<String, Object?> buildMcpSnapshot({
  required Set<McpCategory> categories,
  required Map<String, Map<String, double>> byKindDay,
  required Map<String, LifeDomain> domains,
  required Map<String, String> labels,
  required List<CrossMetricInsight> insights,
  required DateTime now,
  int periodDays = kMcpSnapshotDays,
  Set<String> excludedKinds = const {},
  Map<String, Set<LifeDomain>> kindAreas = const {},
  Map<String, McpCategory> kindArea = kMcpKindArea,
}) {
  if (!kMcpPeriodDays.contains(periodDays)) {
    throw ArgumentError.value(periodDays, 'periodDays');
  }
  final today = DateTime(now.year, now.month, now.day);
  final first = today.subtract(Duration(days: periodDays - 1));
  String key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final from = key(first);
  final to = key(today);

  final inScope = <String>{};
  final metrics = <String, Object?>{};
  for (final kind in byKindDay.keys.toList()..sort()) {
    // L2-175: the area of the kind itself, and below the areas of its cells.
    final category = kindArea[kind];
    if (category == null || !categories.contains(category)) continue;
    final last = mcpCategoryOfDomain(domains[kind]);
    if (last == null || !categories.contains(last)) continue;
    // L2-167: a kind written in several areas goes only when every one of
    // them is chosen; its days are not told apart by area.
    final areas = kindAreas[kind] ?? const <LifeDomain>{};
    if (areas.any((a) {
      final c = mcpCategoryOfDomain(a);
      return c == null || !categories.contains(c);
    })) {
      continue;
    }
    if (kMcpNeverShared.contains(kind)) continue;
    // L2-167: a health platform in the source chain: no output, in any area.
    if (excludedKinds.contains(kind) || kMcpPlatformOnlyKinds.contains(kind)) {
      continue;
    }
    // L2-167: [labels] holds the word for a kind in the person's language;
    // a kind without one (a raw id, a name stored in another language) does
    // not go.
    final label = labels[kind]?.trim();
    if (label == null || label.isEmpty) continue;
    final days = <String, double>{
      for (final e in byKindDay[kind]!.entries)
        if (e.key.compareTo(from) >= 0 && e.key.compareTo(to) <= 0)
          e.key: e.value,
    };
    if (days.isEmpty) continue;
    inScope.add(kind);
    metrics[kind] = {
      'category': category.name,
      'label': label,
      // L2-175: the server answers only with metrics that carry this mark.
      'origin': kMcpOriginPerson,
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
