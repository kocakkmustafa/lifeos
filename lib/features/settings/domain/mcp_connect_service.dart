import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';

/// K6-A istemci akışı: bağlantı kur, özeti yenile, iptal et, günlüğü oku.
/// Sunucu (`mcp` edge function + `mcp_private` şeması) canlı değilken
/// varsayılan [McpRemote] kullanılamaz döner ve hiçbir şey gönderilmez.
///
/// Yayın bayrağı: `--dart-define=ENABLE_MCP=true`. Kapalıyken Ayarlar'da
/// giriş noktası görünmez (sunucu ve kurucu onayı gelene kadar).
abstract final class McpConfig {
  static const enabled = bool.fromEnvironment('ENABLE_MCP');
}

/// Sunucudaki erişim günlüğü satırı: içerik yok (tasarım §11.2).
class McpAccessEntry {
  const McpAccessEntry({
    required this.at,
    required this.tool,
    required this.category,
    required this.itemCount,
  });

  final DateTime at;
  final String tool;
  final String? category;
  final int itemCount;
}

class McpUnavailable implements Exception {
  const McpUnavailable();
}

/// Sunucu ucu. Gerçek uygulama sunucu canlıya alınınca `lib/app/di`'de
/// takılır; şimdilik [DisabledMcpRemote].
abstract class McpRemote {
  bool get available;

  Future<void> register({
    required McpTokenRecord record,
    required String keySha256,
    required McpEnvelope envelope,
  });

  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  });

  Future<void> revoke(String tokenId);

  Future<List<McpAccessEntry>> accessLog(String tokenId);
}

class DisabledMcpRemote implements McpRemote {
  const DisabledMcpRemote();

  @override
  bool get available => false;

  @override
  Future<void> register({
    required McpTokenRecord record,
    required String keySha256,
    required McpEnvelope envelope,
  }) => Future.error(const McpUnavailable());

  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) => Future.error(const McpUnavailable());

  @override
  Future<void> revoke(String tokenId) async {}

  @override
  Future<List<McpAccessEntry>> accessLog(String tokenId) async => const [];
}

/// Anahtar kasası: token anahtarı yalnız özet yenilemek için tutulur.
abstract class McpKeyVault {
  Future<List<int>?> read(String tokenId);
  Future<void> write(String tokenId, List<int> key);
  Future<void> delete(String tokenId);
}

class SecureMcpKeyVault implements McpKeyVault {
  const SecureMcpKeyVault();

  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  static String _key(String tokenId) => 'mcp.key.$tokenId';

  @override
  Future<List<int>?> read(String tokenId) async {
    final v = await _secure.read(key: _key(tokenId));
    return v == null ? null : base64Decode(v);
  }

  @override
  Future<void> write(String tokenId, List<int> key) =>
      _secure.write(key: _key(tokenId), value: base64Encode(key));

  @override
  Future<void> delete(String tokenId) => _secure.delete(key: _key(tokenId));
}

/// Bağlantı kayıtları (sır içermez) SharedPreferences'ta.
class McpTokenStore {
  const McpTokenStore();
  static const prefsKey = 'mcp.tokens.v1';

  Future<List<McpTokenRecord>> list() async {
    final raw = (await SharedPreferences.getInstance()).getString(prefsKey);
    if (raw == null) return const [];
    return [
      for (final j in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
        McpTokenRecord.fromJson(j),
    ];
  }

  Future<void> saveAll(List<McpTokenRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(
      prefsKey,
      jsonEncode([for (final r in records) r.toJson()]),
    )) {
      throw StateError('MCP token list was not saved');
    }
  }
}

/// Özet girdisi: çağıran (ekran) güncel içgörü görünümünden kurar.
typedef McpSnapshotSource =
    Future<Map<String, Object?>> Function(Set<McpCategory> categories);

class McpConnectService {
  McpConnectService({
    required this.remote,
    required this.vault,
    this.store = const McpTokenStore(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final McpRemote remote;
  final McpKeyVault vault;
  final McpTokenStore store;
  final DateTime Function() _clock;

  /// Yeni bağlantı. Dönen token metni ekranda BİR KEZ gösterilir; burada
  /// saklanmaz. Sunucu kayda almazsa hiçbir şey yerelde kalmaz.
  Future<String> connect({
    required String label,
    required Set<McpCategory> categories,
    required int days,
    required Set<String> enabledSensitive,
    required McpSnapshotSource snapshot,
  }) async {
    if (!remote.available) throw const McpUnavailable();
    final scope = categories.intersection(
      allowedMcpCategories(enabledSensitive),
    );
    if (scope.isEmpty || !kMcpDurationDays.contains(days)) {
      throw ArgumentError('empty scope or unsupported duration');
    }
    final now = _clock();
    final secret = McpTokenSecret.generate();
    final record = McpTokenRecord(
      tokenId: secret.tokenId,
      label: label.trim().isEmpty ? 'AI' : label.trim(),
      categories: scope,
      createdAt: now,
      expiresAt: now.add(Duration(days: days)),
    );
    final envelope = await McpEnvelope.seal(
      snapshot: await snapshot(scope),
      key: secret.key,
      tokenId: secret.tokenId,
    );
    await remote.register(
      record: record,
      keySha256: McpEnvelope.keySha256Hex(secret.key),
      envelope: envelope,
    );
    await vault.write(secret.tokenId, secret.key);
    await store.saveAll([...await store.list(), record]);
    return secret.token;
  }

  /// Açık tokenların özetini yeniler; K3'te kapanan kategori o an düşer.
  Future<void> refreshAll({
    required Set<String> enabledSensitive,
    required McpSnapshotSource snapshot,
  }) async {
    if (!remote.available) return;
    final now = _clock();
    for (final r in await store.list()) {
      if (!r.isActive(now)) continue;
      final key = await vault.read(r.tokenId);
      if (key == null) continue;
      final scope = r.effectiveCategories(enabledSensitive);
      await remote.refresh(
        tokenId: r.tokenId,
        categories: scope,
        envelope: await McpEnvelope.seal(
          snapshot: await snapshot(scope),
          key: key,
          tokenId: r.tokenId,
        ),
      );
    }
  }

  /// Tek dokunuşla iptal: anahtar cihazdan hemen silinir, kayıt iptal
  /// olarak kalır (günlük görülebilsin), sunucuya iptal gider.
  Future<void> revoke(String tokenId) async {
    final now = _clock();
    await vault.delete(tokenId);
    await store.saveAll([
      for (final r in await store.list())
        r.tokenId == tokenId && r.revokedAt == null ? r.revoked(now) : r,
    ]);
    await remote.revoke(tokenId);
  }
}

final mcpRemoteProvider = Provider<McpRemote>(
  (ref) => const DisabledMcpRemote(),
);

final mcpConnectServiceProvider = Provider<McpConnectService>(
  (ref) => McpConnectService(
    remote: ref.watch(mcpRemoteProvider),
    vault: const SecureMcpKeyVault(),
  ),
);

final mcpTokensProvider = FutureProvider<List<McpTokenRecord>>(
  (ref) => const McpTokenStore().list(),
);
