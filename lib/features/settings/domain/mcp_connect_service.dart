import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_code_grant.dart';
import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/one_answer_per_key.dart';

/// K6-A istemci akışı: bağlantı kur, özeti yenile, iptal et, günlüğü oku.
/// Sunucu (`mcp` edge function + `mcp_private` şeması) canlı değilken
/// varsayılan [McpRemote] kullanılamaz döner ve hiçbir şey gönderilmez.
///
/// Yayın bayrağı: `--dart-define=ENABLE_MCP=true`. Kapalıyken Ayarlar'da
/// giriş noktası görünmez (sunucu ve onay gelene kadar).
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

/// R4 (dış yapay zekâ / MCP erişimi rızası) yok: sunucuya hiçbir şey gitmez.
///
/// [McpUnavailable]'ın alt türüdür; bağlantı ekranı onu önce ayrı yakalar ve
/// kişiyi izin merkezine götürür (L2-177), "kullanılamıyor" demez.
class McpConsentRequired extends McpUnavailable {
  const McpConsentRequired();
}

/// L2-175: what the recipient does with what it reads, by its own terms.
enum McpTraining { no, yes, choice }

/// L2-175: who receives the data, as entered on the server: shown before the
/// approval. All of it or nothing: a client without a country, terms or the
/// answer on training is not offered.
class McpClientFacts {
  const McpClientFacts({
    required this.name,
    required this.country,
    required this.terms,
    required this.training,
  });

  final String name;

  /// ISO 3166 alpha-2 code, one the app has a name for.
  final String country;

  /// The recipient's own terms, https only.
  final Uri terms;
  final McpTraining training;

  /// The server's answer; null when any part is missing or not readable.
  static McpClientFacts? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['name'];
    final country = json['country'];
    final terms = Uri.tryParse('${json['termsUrl'] ?? ''}');
    final training = McpTraining.values.asNameMap()[json['training']];
    if (name is! String ||
        name.trim().isEmpty ||
        country is! String ||
        !kNamedCountries.contains(country) ||
        terms == null ||
        terms.scheme != 'https' ||
        terms.host.isEmpty ||
        terms.userInfo.isNotEmpty ||
        training == null) {
      return null;
    }
    return McpClientFacts(
      name: name,
      country: country,
      terms: terms,
      training: training,
    );
  }
}

/// Sunucu ucu. Gerçek uygulama `lib/app/di/mcp_providers.dart`'da takılır
/// (yayın bayrağı açıkken); kapalıyken [DisabledMcpRemote].
abstract class McpRemote {
  bool get available;

  /// L2-167: who the client is, when it is entered and [redirectUri] is one
  /// of its return addresses; null for every refusal.
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  });

  /// L2-167: the person's approval of one request; good for one code.
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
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
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) => Future.error(const McpUnavailable());

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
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
    Future<Map<String, Object?>> Function(
      Set<McpCategory> categories,
      int periodDays,
    );

/// L2-167: the person's answer to a request, handed to the client.
class McpApproval {
  const McpApproval(this.redirect, {required this.record});

  /// The return address with the code and the state.
  final Uri redirect;

  /// What was approved (client, areas, end of use); never the code.
  final McpTokenRecord record;
}

/// Another account's connection: not listed, not ended from here.
class McpNotOwner implements Exception {
  const McpNotOwner();
}

class McpConnectService {
  McpConnectService({
    required this.remote,
    required this.vault,
    required this.consentGranted,
    required this.accountId,
    required this.isAdult,
    this.store = const McpTokenStore(),
    DateTime Function()? clock,
    this.random,
  }) : _clock = clock ?? DateTime.now;

  /// R4 etkin mi (LIFE-155). Kapalıyken [approve] ve [refreshAll] sunucuya
  /// HİÇ gitmez; [revoke] / [revokeAll] her zaman çalışır (geri çekme yolu).
  final bool Function() consentGranted;

  /// L2-167: the signed-in account; null without a session.
  final String? Function() accountId;

  /// L2-175: whether the person declared to be an adult on this device. The
  /// router's age gate is the first lock, this is the second: without it no
  /// client is named and nothing approved. Ending an access never asks.
  final bool Function() isAdult;
  final McpRemote remote;
  final McpKeyVault vault;
  final McpTokenStore store;
  final DateTime Function() _clock;

  /// Only for tests; the secure source otherwise.
  final Random? random;

  /// One answer per request ([McpAuthorizeRequest.key]): a second tap or a
  /// retry after a lost answer gets the first one, and no second grant. Held
  /// only for [_answersOf]: an erase of the device's data forgets them all.
  OneAnswerPerKey<McpApproval> _answers = OneAnswerPerKey();
  PrivateDataLifetime _answersOf = PrivateDataLifetime();

  /// Who asks, for the approval screen, or null when the server does not know
  /// the client with this return address. Without a consent nothing is asked.
  Future<McpClientFacts?> clientFacts(McpAuthorizeRequest request) async {
    if (!isAdult()) throw const McpUnavailable();
    if (!consentGranted()) throw const McpConsentRequired();
    if (!remote.available || accountId() == null) {
      throw const McpUnavailable();
    }
    return remote.clientFacts(
      clientId: request.clientId,
      redirectUri: request.redirectUri.toString(),
    );
  }

  /// The person approved [request] for [categories] and [periodDays] of data.
  /// The summary is made and sealed here, the server gets the digest of a new
  /// code and the key sealed with it; the client gets the code in the answer.
  /// What the server did not take leaves nothing here. When the data of the
  /// device is erased meanwhile, the approval ends with
  /// [BackupOperationCancelled] and leaves nothing here either.
  Future<McpApproval> approve({
    required McpAuthorizeRequest request,
    required String clientName,
    required Set<McpCategory> categories,
    required int periodDays,
    required Set<String> enabledSensitive,
    required McpSnapshotSource snapshot,
    String? expectedOwner,
  }) async {
    if (!isAdult()) throw const McpUnavailable();
    // The held answer belongs to one account and is given only while the
    // consent stands; a refused or failed attempt may be tried again.
    if (!consentGranted()) throw const McpConsentRequired();
    final owner = accountId();
    if (owner == null) throw const McpUnavailable();
    // The request was shown to [expectedOwner]; nobody else approves it.
    if (expectedOwner != null && owner != expectedOwner) {
      throw const McpNotOwner();
    }
    if (!_answersOf.isCurrent) {
      final lifetime = PrivateDataLifetime()..checkCurrent();
      _answers = OneAnswerPerKey();
      _answersOf = lifetime;
    }
    final lifetime = _answersOf;
    return _answers.answer(
      '$owner\n${request.key}',
      () => _approve(
        request: request,
        clientName: clientName,
        categories: categories,
        periodDays: periodDays,
        enabledSensitive: enabledSensitive,
        snapshot: snapshot,
        lifetime: lifetime,
      ),
    );
  }

  Future<McpApproval> _approve({
    required McpAuthorizeRequest request,
    required String clientName,
    required Set<McpCategory> categories,
    required int periodDays,
    required Set<String> enabledSensitive,
    required McpSnapshotSource snapshot,
    required PrivateDataLifetime lifetime,
  }) async {
    // [approve] asked the consent and the account just before.
    final owner = accountId();
    if (!remote.available || owner == null) throw const McpUnavailable();
    var scope = categories.intersection(allowedMcpCategories(enabledSensitive));
    if (request.askedCategories.isNotEmpty) {
      scope = scope.intersection(request.askedCategories);
    }
    if (scope.isEmpty || !kMcpPeriodDays.contains(periodDays)) {
      throw ArgumentError('empty scope or unsupported period');
    }
    final now = _clock();
    final secret = McpTokenSecret.generate(random);
    final code = McpCodeGrant.newCode(random);
    final record = McpTokenRecord(
      tokenId: secret.tokenId,
      label: clientName,
      categories: scope,
      createdAt: now,
      expiresAt: now.add(kMcpGrantLifetime),
      ownerId: owner,
      periodDays: periodDays,
    );
    final envelope = await McpEnvelope.seal(
      snapshot: await snapshot(scope, periodDays),
      key: secret.key,
      tokenId: secret.tokenId,
    );
    final wrappedKey = await McpCodeGrant.wrapKey(
      code: code,
      tokenId: secret.tokenId,
      key: secret.key,
    );
    lifetime.checkCurrent();
    await remote.authorize(
      request: request,
      record: record,
      codeSha256: McpCodeGrant.codeSha256Hex(code),
      keySha256: McpEnvelope.keySha256Hex(secret.key),
      wrappedKey: wrappedKey,
      envelope: envelope,
    );
    try {
      await _keep(record, secret.key, lifetime);
    } catch (_) {
      // Not kept here means not listed and not revocable here: the server
      // ends it at once, and the client never gets the code. Asked with the
      // session of the account that made it, and no other.
      if (accountId() == owner) {
        try {
          await remote.revoke(secret.tokenId);
        } catch (_) {
          // The unused code ends by itself within minutes.
        }
      }
      rethrow;
    }
    // L2-169: the consent was withdrawn, or the account changed, while the
    // server took the approval. Withdrawing ended every listed connection,
    // but this one was not listed yet: it ends here, and the client never
    // gets the code.
    if (!consentGranted() || accountId() != owner) {
      await _endHere(record.tokenId, owner);
      throw const McpConsentRequired();
    }
    return McpApproval(request.answer({'code': code}), record: record);
  }

  /// Keeps the key and the record of a new connection, both or none. An erase
  /// of the device's data that begins meanwhile waits until they are taken
  /// back; after one nothing is written.
  Future<void> _keep(
    McpTokenRecord record,
    List<int> key,
    PrivateDataLifetime lifetime,
  ) async {
    lifetime.checkCurrent();
    final operation = BackupLifecycle.begin();
    try {
      await vault.write(record.tokenId, key);
      await _append(record);
      lifetime.checkCurrent();
    } catch (_) {
      try {
        await vault.delete(record.tokenId);
      } catch (_) {
        // The server ends the connection all the same.
      }
      try {
        await _remove(record.tokenId);
      } catch (_) {
        // The same.
      }
      rethrow;
    } finally {
      operation.close();
    }
  }

  /// Ends [tokenId] here at once and asks the server only while [owner] is
  /// the signed-in account; otherwise it waits for [owner].
  Future<bool> _endHere(String tokenId, String owner) async {
    // The key first: whatever fails below, it opens nothing any more.
    try {
      await vault.delete(tokenId);
    } catch (_) {
      // An ended key opens nothing; dropEndedKeys tries again.
    }
    final now = _clock();
    Object? unsaved;
    try {
      await _edit(
        tokenId,
        (r) => r.revokedAt == null ? r.revoked(now, pending: true) : r,
      );
    } catch (e) {
      // Not kept as waiting: the server is asked all the same, now.
      unsaved = e;
    }
    final sent = accountId() == owner && await _send(tokenId);
    if (unsaved != null && !sent) throw unsaved;
    return sent;
  }

  /// The person said no: the client hears `access_denied`, nothing is asked
  /// of the server and nothing is kept.
  Uri deny(McpAuthorizeRequest request) =>
      request.answer({'error': 'access_denied'});

  /// The connections of the signed-in account. Keys of ended connections
  /// leave the device first ([dropEndedKeys]).
  Future<List<McpTokenRecord>> list() async {
    try {
      await dropEndedKeys();
    } catch (_) {
      // The list is shown all the same; the next start or list tries again.
    }
    try {
      // L2-169: what waits to reach the server is sent first.
      await sendPendingRevokes();
    } catch (_) {
      // Still waiting; shown as such.
    }
    final owner = accountId();
    if (owner == null) return const [];
    return [
      for (final r in await store.list())
        if (r.ownerId == owner) r,
    ];
  }

  /// L2-168: the key of every connection that ended (its time ran out, or it
  /// was revoked) leaves this device; the record stays for its log. Of every
  /// account on the device: an ended key opens nothing for anybody. Called at
  /// start and before each list. Returns how many keys went.
  Future<int> dropEndedKeys() async {
    final now = _clock();
    var dropped = 0;
    for (final r in await store.list()) {
      if (r.isActive(now)) continue;
      // One key the store cannot read or delete does not keep the others.
      try {
        if (await vault.read(r.tokenId) == null) continue;
        await vault.delete(r.tokenId);
        dropped++;
      } catch (_) {
        continue;
      }
    }
    return dropped;
  }

  /// Açık tokenların özetini yeniler; K3'te kapanan kategori o an düşer.
  Future<void> refreshAll({
    required Set<String> enabledSensitive,
    required McpSnapshotSource snapshot,
  }) async {
    if (!consentGranted() || !remote.available || !isAdult()) return;
    final lifetime = PrivateDataLifetime();
    final now = _clock();
    for (final r in await list()) {
      if (!r.isActive(now)) continue;
      final key = await vault.read(r.tokenId);
      if (key == null) continue;
      final scope = r.effectiveCategories(enabledSensitive);
      final envelope = await McpEnvelope.seal(
        snapshot: await snapshot(scope, r.periodDays),
        key: key,
        tokenId: r.tokenId,
      );
      // Erased since: what was read before it does not go.
      if (!lifetime.isCurrent) return;
      await remote.refresh(
        tokenId: r.tokenId,
        categories: scope,
        envelope: envelope,
      );
    }
  }

  /// Tek dokunuşla iptal: anahtar cihazdan hemen silinir, kayıt iptal
  /// olarak kalır (günlük görülebilsin), sunucuya iptal gider. Başka bir
  /// hesabın bağlantısı buradan bitirilmez ([McpNotOwner]).
  ///
  /// L2-169: the connection is ended here at once, before the server is
  /// asked. When the server cannot be reached the record says so
  /// ([McpTokenRecord.revokePending]), survives a restart and is sent again
  /// by [sendPendingRevokes] for this account only. True when the server took
  /// it now, false while it waits.
  Future<bool> revoke(String tokenId) async {
    final owner = accountId();
    final mine = (await store.list()).where(
      (r) => r.tokenId == tokenId && r.ownerId == owner,
    );
    if (owner == null || mine.isEmpty) throw const McpNotOwner();
    // Kept as waiting first: a stop between here and the answer leaves it to
    // be sent again, never forgotten.
    return _endHere(tokenId, owner);
  }

  /// L2-169: revocations that could not reach the server, sent again for the
  /// signed-in account only; another account's wait until it signs in here.
  /// One that is long past its end is no longer sent: the server closed it by
  /// itself ([kMcpRevokeWaitEnd]). Returns how many still wait.
  Future<int> sendPendingRevokes() {
    final owner = accountId();
    if (owner == null) return Future.value(0);
    // One send at a time per account; another account's own goes on.
    return _sending[owner] ??= _sendPending(owner).whenComplete(() {
      // In memory only; nothing of it is stored.
      _sending.removeWhere((key, _) => key == owner);
    });
  }

  final Map<String, Future<int>> _sending = {};

  Future<int> _sendPending(String owner) async {
    var waiting = 0;
    for (final r in await store.list()) {
      if (!r.revokePending || r.ownerId != owner) continue;
      if (_clock().isAfter(r.expiresAt.add(kMcpRevokeWaitEnd))) {
        await _edit(r.tokenId, _settled);
        continue;
      }
      // Asked with the session of the account that made it, and no other.
      if (accountId() != owner || !await _send(r.tokenId)) waiting++;
    }
    return waiting;
  }

  /// Asks the server once; the waiting mark goes only when it answered.
  Future<bool> _send(String tokenId) async {
    try {
      await remote.revoke(tokenId);
    } catch (_) {
      return false;
    }
    try {
      await _edit(tokenId, _settled);
    } catch (_) {
      // The server took it; a mark left behind only sends it once more.
    }
    return true;
  }

  static McpTokenRecord _settled(McpTokenRecord r) =>
      r.revokePending ? r.revoked(r.revokedAt!) : r;

  /// One change of one record.
  Future<void> _edit(
    String tokenId,
    McpTokenRecord Function(McpTokenRecord) change,
  ) => _write(
    (records) => [
      for (final r in records) r.tokenId == tokenId ? change(r) : r,
    ],
  );

  Future<void> _append(McpTokenRecord record) =>
      _write((records) => [...records, record]);

  Future<void> _remove(String tokenId) => _write(
    (records) => [
      for (final r in records)
        if (r.tokenId != tokenId) r,
    ],
  );

  /// One change of the list, read fresh and written in turn with the others
  /// of this service.
  Future<void> _write(
    List<McpTokenRecord> Function(List<McpTokenRecord>) change,
  ) {
    final next = _writes.then(
      (_) async => store.saveAll(change(await store.list())),
    );
    _writes = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  Future<void> _writes = Future.value();

  /// R4 geri çekilince: hesabın açık tüm belirteçleri iptal edilir (anahtar
  /// cihazdan silinir, kayıt iptal olarak kalır, sunucuya iptal gider). Biri
  /// sunucuya iletilemese de diğerleri sürer; iletilemeyenlerin sayısı döner
  /// (L2-169: they wait and are sent again).
  Future<int> revokeAll() async {
    var failed = 0;
    for (final r in await list()) {
      if (r.revokedAt != null) continue;
      try {
        if (!await revoke(r.tokenId)) failed++;
      } catch (_) {
        failed++;
      }
    }
    return failed;
  }
}

/// L2-169: how long after its end a revocation that could not be sent is
/// still sent. The server ends every access within 20 minutes of its own
/// start (`tokens_open_is_short`); the rest is room for a phone clock that is
/// off.
const Duration kMcpRevokeWaitEnd = Duration(hours: 1);

final mcpRemoteProvider = Provider<McpRemote>(
  (ref) => const DisabledMcpRemote(),
);

/// L2-175: the age declaration of this device, read each time it is asked.
final mcpIsAdultProvider = Provider<bool Function()>(
  (ref) =>
      () => HiveService.readAgeDeclaration() == 'adult',
);

final mcpConnectServiceProvider = Provider<McpConnectService>(
  (ref) => McpConnectService(
    remote: ref.watch(mcpRemoteProvider),
    vault: const SecureMcpKeyVault(),
    accountId: () => ref.read(consentAccountIdProvider),
    isAdult: ref.watch(mcpIsAdultProvider),
    consentGranted: () => ref
        .read(consentSnapshotProvider)
        .isGranted(
          ConsentPurpose.externalAccess,
          accountId: ref.read(consentAccountIdProvider),
        ),
  ),
);

final mcpTokensProvider = FutureProvider<List<McpTokenRecord>>(
  (ref) => ref.watch(mcpConnectServiceProvider).list(),
);

/// L2-167: the target of this app's external access, the same address the
/// server function names (`supabase/functions/mcp/transport.ts`); null
/// without a server.
String? mcpResource(String supabaseUrl) {
  final base = Uri.tryParse(supabaseUrl);
  if (base == null || base.scheme != 'https' || base.host.isEmpty) return null;
  return base.replace(path: '/functions/v1/mcp', query: null).toString();
}

/// L2-167: the approval screen's route; reached only through the link.
const String kMcpAuthorizePath = '/settings/mcp/authorize';

/// L2-167: the request that came in through the link, held until the
/// approval screen takes it. Never written anywhere.
class McpAuthorizeInbox {
  Uri? _pending;

  void offer(Uri uri) => _pending = uri;

  /// Hands the request over once.
  Uri? take() {
    final u = _pending;
    _pending = null;
    return u;
  }
}

final McpAuthorizeInbox mcpAuthorizeInbox = McpAuthorizeInbox();
