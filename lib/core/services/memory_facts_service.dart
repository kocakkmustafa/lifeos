import 'package:meta/meta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/guest_memory_job.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_scope_claim.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';

/// Manages the AI Companion's long-term memory cards. Backed by the encrypted
/// `ai_memory_facts` Hive box (AES-256 via [HiveEncryptionService]).
///
/// Capacity is bounded so the prompt budget stays predictable — when the cap
/// is exceeded the lowest-confidence, least-recently-used fact is evicted.
/// Soft-deleted facts are retained for [_softDeleteRetention] days, counted
/// from the deletion time (`deletedAt`), so the audit trail covers the user's
/// right-to-be-forgotten request. Legacy tombstones without `deletedAt` get
/// stamped on the first purge pass and expire 30 days after that. A rejected
/// derived insight leaves a content-free marker instead (YENİ-61c).
class MemoryFactsService {
  final _lifetime = PrivateDataLifetime();
  MemoryFactsService()
    : _readBox = HiveService.aiMemoryFactsBox,
      _scopeOf = ScopeService.currentScope,
      _legacyOwnerOf = _resolveLegacyOwner;

  /// [scope] and [legacyOwner] default to the real scope and the shared
  /// legacy rule ([LegacyScopeClaim]).
  @visibleForTesting
  MemoryFactsService.forTesting(
    this._readBox, {
    String Function()? scope,
    String? Function(String scope)? legacyOwner,
  }) : _scopeOf = scope ?? ScopeService.currentScope,
       _legacyOwnerOf = legacyOwner ?? _resolveLegacyOwner;

  final Box<Map>? Function() _readBox;
  final String Function() _scopeOf;
  final String? Function(String scope) _legacyOwnerOf;

  /// YENI-80a: rows written before per-account keys (key == plain id) go to
  /// the one account the device knows, else stay hidden from everyone.
  /// One decision with the people cards (L2-083).
  static String? _resolveLegacyOwner(String scope) =>
      GuestLegacyRows.memoryOwnerOf(scope);

  /// Current scope; null (fail closed: read and write nothing) if unknown.
  String? _scope() {
    final scope = _scopeOf();
    return scope.isEmpty ? null : scope;
  }

  static String _key(String scope, String id) => '$scope::$id';

  /// Rows this scope owns: its `<scope>::<id>` rows, plus unscoped legacy
  /// rows (key == id) when the legacy rule gives them to this scope.
  /// Key -> raw row. Never contains another scope's or hidden legacy rows.
  ///
  /// L2-022: a guest row whose move was cut between "written to the account"
  /// and "removed here" already belongs to the account: the guest area does
  /// not show it.
  Map<String, Map> _mine(Box<Map> box, String scope) {
    final out = _rows(box, scope);
    if (scope != ScopeService.guestScope || out.isEmpty) return out;
    for (final job in GuestMemoryJob.unfinished(box)) {
      if (job.factsDone) continue;
      out.removeWhere(
        (_, raw) => ScopeKeyMove.deepEq(
          box.get(_key(job.scope, raw['id'] as String)),
          raw,
        ),
      );
    }
    return out;
  }

  Map<String, Map> _rows(Box<Map> box, String scope) {
    final legacyVisible = _legacyOwnerOf(scope) == scope;
    final out = <String, Map>{};
    for (final key in box.keys) {
      if (key is! String) continue;
      final raw = box.get(key);
      if (raw == null) continue;
      final id = raw['id'];
      if (id is! String) continue;
      if (key == _key(scope, id) || (legacyVisible && key == id)) {
        out[key] = raw;
      }
    }
    return out;
  }

  /// Key under which [scope] reads and writes the row [id]: `<scope>::<id>`,
  /// or the plain legacy key while the guest area still holds that row
  /// unadopted (see [_adoptLegacy]).
  String _rowKey(Box<Map> box, String scope, String id) {
    final scoped = _key(scope, id);
    if (scope != ScopeService.guestScope || box.containsKey(scoped)) {
      return scoped;
    }
    final legacy = box.get(id);
    if (legacy == null || legacy['id'] != id) return scoped;
    return _legacyOwnerOf(scope) == scope ? id : scoped;
  }

  /// Moves this scope's claimed legacy rows to `<scope>::<id>` (once). A
  /// scoped row that already exists wins; the legacy row is then dropped.
  ///
  /// The guest area never adopts: its claim is not final (the first account
  /// that appears claims the legacy rows), so the guest reads and edits them
  /// in place ([_rowKey]) and they stay claimable.
  ///
  /// L2-022: every mutation starts here, so an interrupted move of guest facts
  /// is finished first; nobody edits a row that is still in two places.
  Future<void> _adoptLegacy(Box<Map> box, String scope) async {
    for (final job in GuestMemoryJob.unfinished(box)) {
      if (!job.factsDone) await _moveGuestFacts(box, job);
    }
    if (scope == ScopeService.guestScope) return;
    if (_legacyOwnerOf(scope) != scope) return;
    for (final key in box.keys.toList()) {
      if (key is! String) continue;
      final raw = box.get(key);
      if (raw == null || raw['id'] != key) continue;
      final scoped = _key(scope, key);
      if (!box.containsKey(scoped)) await box.put(scoped, raw);
      await box.delete(key);
    }
  }

  // ── L2-022: the guest area's facts, moved to one account on request ──

  /// Guest rows that would move to [to] now, as (old key, new key).
  ///
  /// Never moved: a row whose id or (while active) sentence the account
  /// already has, and active facts beyond the free room under [maxFacts]; the
  /// most recently used go first. They stay in the guest area untouched.
  /// Deleted rows move along: a rejected insight stays rejected and a deleted
  /// fact still expires.
  List<({String from, String to, bool active, bool overOffer})> _movable(
    Box<Map> box,
    String to,
  ) {
    bool active(Map raw) => raw['deleted'] != true;
    // L2-099: an offer is not memory. It takes no room, its sentence blocks
    // nothing, and the guest's decision on the same relation (kept, or a no)
    // replaces the account's open offer.
    bool offer(Map raw) => active(raw) && raw['pending'] == true;
    final theirs = _rows(box, to).values;
    final offers = {
      for (final raw in theirs)
        if (offer(raw)) raw['id'],
    };
    final ids = {for (final raw in theirs) raw['id']};
    final sentences = {
      for (final raw in theirs)
        if (active(raw) && !offer(raw)) raw['content'],
    };
    var room =
        maxFacts - theirs.where((raw) => active(raw) && !offer(raw)).length;
    String used(Map raw) => '${raw['lastUsedAt'] ?? raw['addedAt']}';
    final mine = _rows(box, ScopeService.guestScope).entries.toList()
      ..sort((a, b) => used(b.value).compareTo(used(a.value)));
    final out = <({String from, String to, bool active, bool overOffer})>[];
    for (final MapEntry(:key, value: raw) in mine) {
      final overOffer = offers.contains(raw['id']) && !offer(raw);
      if (!ids.add(raw['id']) && !overOffer) continue;
      final live = active(raw) && !offer(raw);
      if (live && (room <= 0 || !sentences.add(raw['content']))) continue;
      if (live) room--;
      out.add((
        from: key,
        to: _key(to, raw['id'] as String),
        active: live,
        overOffer: overOffer,
      ));
    }
    return out;
  }

  /// Runs inside the queue. Row by row: write, flush, read back, then remove
  /// the old one ([ScopeKeyMove]); it can be cut anywhere and repeated.
  Future<GuestMemoryJob> _moveGuestFacts(
    Box<Map> box,
    GuestMemoryJob job,
  ) async {
    // Rows an earlier, interrupted run had already written to the account.
    for (final MapEntry(:key, value: raw) in _rows(
      box,
      ScopeService.guestScope,
    ).entries) {
      final there = box.get(_key(job.scope, raw['id'] as String));
      if (ScopeKeyMove.deepEq(there, raw)) await box.delete(key);
    }
    for (final row in _movable(box, job.scope)) {
      // L2-099: the account's open offer gives way; cut here, the next run
      // finds the id free and moves the guest's row.
      if (row.overOffer) await box.delete(row.to);
      if (!await ScopeKeyMove.moveKey(box, row.from, row.to)) {
        throw StateError('Guest memory fact could not be moved');
      }
    }
    final done = job.done(facts: true);
    await done.save(box);
    return done;
  }

  /// [scope]'s answer, how many visible guest facts could move to it, how many
  /// would stay ([_movable]) and whether another account's move is unfinished. Null: storage unavailable.
  ({GuestMemoryJob? job, int facts, int staying, bool otherUnfinished})?
  guestMemoryState(String scope) {
    final box = _box();
    if (box == null || !box.isOpen) return null;
    final facts = _movable(box, scope).where((row) => row.active).length;
    final visible = _mine(box, ScopeService.guestScope).values
        .where((raw) => raw['deleted'] != true && raw['pending'] != true)
        .length;
    return (
      job: GuestMemoryJob.read(box, scope),
      facts: facts,
      staying: visible > facts ? visible - facts : 0,
      otherUnfinished: GuestMemoryJob.unfinished(
        box,
      ).any((job) => job.scope != scope),
    );
  }

  /// Unfinished moves of any account; null: storage unavailable.
  List<GuestMemoryJob>? unfinishedGuestMoves() {
    final box = _box();
    return box == null || !box.isOpen ? null : GuestMemoryJob.unfinished(box);
  }

  /// Does any fact still lie under its bare id, from before per-account keys?
  bool? hasUnscopedFacts() {
    final box = _box();
    if (box == null || !box.isOpen) return null;
    return box.keys.any((key) => key is String && box.get(key)?['id'] == key);
  }

  /// Writes the "move" answer of [scope], about the brain cells [cells]
  /// (stored id -> version) and the people cards [people] (L2-083). An
  /// unfinished job is returned as it is; null while
  /// another account's move is unfinished.
  Future<GuestMemoryJob?> beginGuestMove(
    String scope, {
    Map<String, String>? cells,
    List<String>? people,
  }) => _serial(() async {
    final box = _guestMoveBox(scope);
    for (final job in GuestMemoryJob.unfinished(box)) {
      return job.scope == scope ? job : null;
    }
    final job = GuestMemoryJob(
      scope: scope,
      answer: GuestMemoryAnswer.moving,
      at: DateTime.now(),
      cells: cells,
      people: people,
    );
    await job.save(box);
    return job;
  });

  /// Writes the "keep apart" answer. A move already begun is not undone.
  Future<void> declineGuestMove(String scope) => _serial(() async {
    final box = _guestMoveBox(scope);
    if (GuestMemoryJob.read(box, scope)?.isMoving ?? false) return;
    await GuestMemoryJob(
      scope: scope,
      answer: GuestMemoryAnswer.separate,
      at: DateTime.now(),
    ).save(box);
  });

  /// Marks the brain part of [scope]'s move as finished, moves the facts and
  /// closes the job. Without an unfinished job it does nothing.
  Future<void> finishGuestMove(String scope) => _serial(() async {
    final box = _guestMoveBox(scope);
    var job = GuestMemoryJob.read(box, scope);
    if (job == null || !job.isMoving) return;
    if (!job.brainDone) {
      job = job.done(brain: true);
      await job.save(box);
    }
    if (job.isMoving) await _moveGuestFacts(box, job);
  });

  Box<Map> _guestMoveBox(String scope) {
    if (scope.isEmpty || scope == ScopeService.guestScope) {
      throw ArgumentError.value(scope, 'scope');
    }
    final box = _box();
    if (box == null || !box.isOpen) {
      throw StateError('Memory facts box is not open.');
    }
    return box;
  }

  /// Hard cap on stored (non-deleted) facts. ~50 sentences ≈ ~500 tokens.
  static const int maxFacts = 50;

  /// Maximum number of facts injected into a single Gemini prompt.
  static const int promptInjectionLimit = 20;

  /// Soft-delete retention before hard purge.
  static const Duration _softDeleteRetention = Duration(days: 30);
  static const Duration _clockSkewTolerance = Duration(days: 1);

  static const _uuid = Uuid();

  Box<Map>? _box() => _lifetime.isCurrent ? _readBox() : null;

  /// YENİ-61c: every mutation of the memory box runs in this one FIFO queue
  /// (shared by all instances), so a delete cannot land between the snapshot
  /// and the writes of another operation and be overwritten. A queued body
  /// must never call another queued method (it would wait for itself).
  static Future<void> _queueTail = Future<void>.value();

  /// Tests: a widget test's queue lives in its fake clock zone and would never
  /// run in the next test; each test starts with an empty queue.
  @visibleForTesting
  static void resetQueueForTest() => _queueTail = Future<void>.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queueTail.then((_) => _lifetime.run(action));
    _queueTail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// Soft-deleted copy of [f], stamped with the deletion time.
  MemoryFact _tombstone(MemoryFact f) =>
      f.copyWith(deleted: true, deletedAt: DateTime.now().toIso8601String());

  /// All non-deleted facts, sorted by `lastUsedAt` desc (most recently
  /// referenced first), tie-breaking by confidence desc.
  List<MemoryFact> all() => snapshotIfAvailable() ?? const [];

  /// Null means unavailable storage, not a confirmed empty collection.
  /// UI refreshes must retain their last known items in that case.
  List<MemoryFact>? snapshotIfAvailable() {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return null;
    return _activeFacts(box, scope);
  }

  List<MemoryFact> _activeFacts(Box<Map> box, String scope) {
    final facts = _mine(box, scope).values
        .map((raw) => MemoryFact.fromMap(raw))
        .where((f) => !f.deleted)
        .toList();
    facts.sort((a, b) {
      final aUsed = a.lastUsedAt ?? a.addedAt;
      final bUsed = b.lastUsedAt ?? b.addedAt;
      final byUsed = bUsed.compareTo(aUsed);
      if (byUsed != 0) return byUsed;
      return b.confidence.compareTo(a.confidence);
    });
    return facts;
  }

  /// Top [promptInjectionLimit] facts to inject into a Gemini prompt.
  /// Bumps `lastUsedAt` so eviction prefers stale entries.
  Future<List<MemoryFact>> topForPrompt({int? limit}) => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || scope == null) return const [];
    await _adoptLegacy(box, scope);
    // L2-099: a relation offered and not kept, or one the numbers no longer
    // carry, is not memory.
    final picked = _activeFacts(
      box,
      scope,
    ).where((f) => f.inUse).take(limit ?? promptInjectionLimit).toList();
    final now = DateTime.now().toIso8601String();
    for (final fact in picked) {
      await box.put(
        _rowKey(box, scope, fact.id),
        fact.copyWith(lastUsedAt: now).toMap(),
      );
    }
    return picked;
  });

  /// Adds (or merges by exact content match) a fact.
  Future<MemoryFact> add({
    required String content,
    String? category,
    double confidence = 1.0,
    String? onlyScope,
  }) => _serial(() async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Memory fact content cannot be empty.');
    }
    if (confidence < 0 || confidence > 1) {
      throw ArgumentError('Confidence must be in [0, 1].');
    }
    final box = _box();
    final scope = _scope();
    if (box == null || scope == null) {
      throw StateError('Memory facts box is not open.');
    }
    // L2-096: a write meant for one owner never lands in another's memory.
    if (onlyScope != null && scope != onlyScope) {
      throw StateError('Memory owner changed.');
    }
    await _adoptLegacy(box, scope);

    // Merge: if a non-deleted fact has identical content, bump its confidence
    // toward 1.0 instead of duplicating.
    for (final raw in _mine(box, scope).values) {
      final existing = MemoryFact.fromMap(raw);
      // L2-099: the person's own words never join an offer or a relation
      // the numbers no longer carry: those are not in use.
      if (existing.inUse && existing.content == trimmed) {
        final merged = existing.copyWith(
          confidence: (existing.confidence + confidence)
              .clamp(0.0, 1.0)
              .toDouble(),
          category: existing.category ?? category,
        );
        await box.put(_rowKey(box, scope, existing.id), merged.toMap());
        await _maybeEvict(box, scope, keepId: existing.id);
        return merged;
      }
    }

    final fact = MemoryFact(
      id: _uuid.v4(),
      content: trimmed,
      category: category,
      confidence: confidence,
      addedAt: DateTime.now().toIso8601String(),
    );
    await box.put(_rowKey(box, scope, fact.id), fact.toMap());
    // Never evict an existing fact before the new write is confirmed.
    // These are sequential writes, not a transaction: if eviction fails,
    // the new fact may exist above the cap and the error must propagate.
    await _maybeEvict(box, scope, keepId: fact.id);
    return fact;
  });

  /// Soft-deletes a fact (KVKK / GDPR right-to-erasure with audit trail).
  /// v2 L-087: dönüş YAZMANIN sonucudur — yok sayan çağıran, silinmemiş
  /// bir kaydı 'silindi' gösterir (KVKK silme hakkı sahte onaya döner).
  @useResult
  /// [onlyScope]: written only while that owner is signed in (L2-096).
  Future<bool> delete(String id, {String? onlyScope}) => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || scope == null) return false;
    if (onlyScope != null && scope != onlyScope) return false;
    await _adoptLegacy(box, scope);
    final raw = box.get(_rowKey(box, scope, id));
    if (raw == null) return false;
    final existing = MemoryFact.fromMap(raw);
    if (existing.deleted) return false;
    await box.put(_rowKey(box, scope, id), _tombstone(existing).toMap());
    return true;
  });

  /// Hard-purges soft-deleted facts whose deletion ([MemoryFact.deletedAt])
  /// is past the retention window. Called through [purgeIfDue] (app start and
  /// end of the insight sync).
  ///
  /// Legacy tombstones (deleted before `deletedAt` existed) have an unknown
  /// deletion time. They are NOT purged on this pass; they are stamped with
  /// now and purged once the retention passes from then. A missing, unparseable
  /// or more than 1 day future `deletedAt` is re-stamped the same way.
  ///
  /// YENİ-61c: an expired derived tombstone that is not an eviction (user
  /// delete, memory reset, legacy) is not deleted but rewritten to a
  /// content-free rejection marker, so [syncDerived] does not bring the
  /// rejected insight back. Markers are never purged.
  Future<int> purgeExpiredDeletions() => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || scope == null) return 0;
    await _adoptLegacy(box, scope);
    final now = DateTime.now();
    final toRemove = <String>[];
    final toStamp = <MemoryFact>[];
    final toMark = <MemoryFact>[];
    for (final raw in _mine(box, scope).values) {
      final fact = MemoryFact.fromMap(raw);
      if (!fact.deleted || fact.rejectionMarker) continue;
      final when = fact.deletedAt == null
          ? null
          : DateTime.tryParse(fact.deletedAt!);
      // A missing, unparseable or future deletedAt (clock skew, restore from
      // another device) would never expire; re-stamp it with now instead.
      if (when == null || when.isAfter(now.add(_clockSkewTolerance))) {
        toStamp.add(fact);
        continue;
      }
      if (now.difference(when) > _softDeleteRetention) {
        // A rejected derived insight keeps a content-free marker so it is
        // not derived again; an evicted one may come back.
        if (fact.isDerived && !fact.evicted) {
          toMark.add(fact);
        } else {
          toRemove.add(fact.id);
        }
      }
    }
    await RecordErasureHook.erasing([
      for (final fact in toMark) fact.id,
      ...toRemove,
    ], ownerRef: RecordErasureHook.ownerRefOfScope(scope));
    for (final fact in toMark) {
      await box.put(
        _rowKey(box, scope, fact.id),
        fact.toRejectionMarker().toMap(),
      );
      await _forgotten(scope, fact.id);
    }
    for (final fact in toStamp) {
      await box.put(
        _rowKey(box, scope, fact.id),
        fact.copyWith(deletedAt: now.toIso8601String()).toMap(),
      );
    }
    for (final id in toRemove) {
      await box.delete(_rowKey(box, scope, id));
      await _forgotten(scope, id);
    }
    return toRemove.length;
  });

  /// What is removed for good here leaves the copy of the old store too.
  static Future<void> _forgotten(String scope, String id) =>
      RecordErasureHook.forgotten(
        id,
        ownerRef: RecordErasureHook.ownerRefOfScope(scope),
      );

  /// SharedPreferences key of the last [purgeIfDue] run (a timestamp only).
  static const String purgeStampKey = 'memory_facts.last_purge_at';
  static const Duration purgeInterval = Duration(days: 1);

  /// Runs [purgeExpiredDeletions] at most once per [purgeInterval].
  /// null = not due, or the box is not open (then no stamp is written).
  /// Overlapping calls (app start and insight sync) share one run.
  Future<int?> purgeIfDue({DateTime? now}) {
    final running = _purgeInFlight;
    if (running != null) return running;
    final run = _purgeIfDue(
      now ?? DateTime.now(),
    ).whenComplete(() => _purgeInFlight = null);
    _purgeInFlight = run;
    return run;
  }

  static Future<int?>? _purgeInFlight;

  Future<int?> _purgeIfDue(DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    final last = DateTime.tryParse(prefs.getString(purgeStampKey) ?? '');
    // A stamp in the future (clock moved back) does not block the purge.
    if (last != null &&
        !last.isAfter(at) &&
        at.difference(last) < purgeInterval) {
      return null;
    }
    final box = _box();
    if (box == null || !box.isOpen || _scope() == null) return null;
    final purged = await purgeExpiredDeletions();
    await prefs.setString(purgeStampKey, at.toIso8601String());
    return purged;
  }

  /// Updates the content of an existing fact.
  /// [onlyScope]: written only while that owner is signed in (L2-096).
  Future<bool> edit(String id, String newContent, {String? onlyScope}) =>
      _serial(() async {
        final trimmed = newContent.trim();
        if (trimmed.isEmpty) {
          throw ArgumentError('Memory fact content cannot be empty.');
        }
        final box = _box();
        final scope = _scope();
        if (box == null || scope == null) return false;
        if (onlyScope != null && scope != onlyScope) return false;
        await _adoptLegacy(box, scope);
        final raw = box.get(_rowKey(box, scope, id));
        if (raw == null) return false;
        final existing = MemoryFact.fromMap(raw);
        // A tombstone or rejection marker never gets content back.
        if (existing.deleted) return false;
        await box.put(
          _rowKey(box, scope, id),
          existing.copyWith(content: trimmed).toMap(),
        );
        return true;
      });

  /// F3.1 — türetilmiş olguları kaynağın şu anki haliyle eşitler.
  ///
  /// - [derived] içindeki her olgu kimliğine göre yazılır (değiştiyse).
  /// - Kullanıcının sildiği türetilmiş olgu (soft-delete mezar taşı) geri
  ///   getirilmez.
  /// - Önceden türetilmiş olup artık [derived] içinde olmayan olgu KALICI
  ///   silinir: kaynağı silinmiş, değişmiş, kapıdan (FDR + gecikme)
  ///   geçmiyor ya da kategorisi kapatılmıştır. Mezar taşı bu yolda
  ///   silinmez (silinme anından [MemoryFact.deletedAt] 30 gün sonra
  ///   [purgeExpiredDeletions] içeriksiz "reddedildi" işaretine çevirir;
  ///   işaret kalıcıdır, olgu yeniden yazılmaz).
  /// Kullanıcı olgularına dokunmaz. Kutu açık değilse 0 döner.
  /// L2-096: a stored derived fact for which [hold] says yes is left as it
  /// is (its category waits for the person's answer); [derived] must not
  /// hold it.
  Future<int> syncDerived(
    List<MemoryFact> derived, {
    bool Function(MemoryFact fact)? hold,
  }) => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return 0;
    await _adoptLegacy(box, scope);
    var changes = 0;
    final keep = <String>{};
    for (final fact in derived) {
      assert(fact.isDerived, 'syncDerived only accepts derived facts');
      keep.add(fact.id);
      final raw = box.get(_rowKey(box, scope, fact.id));
      if (raw != null) {
        final existing = MemoryFact.fromMap(raw);
        if (existing.deleted) continue; // kullanıcı reddetti
        // L2-099: the person kept one direction. When the numbers now point
        // the other way, the kept sentence is not rewritten into a claim
        // nobody approved: it stays as it was, marked, and is not used.
        // A row from before the direction was stored says it in its sentence.
        final kept =
            existing.positive ??
            (existing.content.contains('tends to be lower')
                ? false
                : existing.content.contains('tends to be higher')
                ? true
                : null);
        if (!existing.pending &&
            kept != null &&
            fact.positive != null &&
            kept != fact.positive) {
          if (!existing.unsupported) {
            await box.put(
              _rowKey(box, scope, fact.id),
              existing.copyWith(unsupported: true).toMap(),
            );
            changes++;
          }
          continue;
        }
        // L2-099: an offer stays an offer and a kept relation stays kept;
        // a kept one the numbers carry again is in use again (the person's
        // yes stands, it is never turned back into an offer that could
        // lapse).
        final pending = existing.pending;
        if (existing.content == fact.content &&
            existing.sensitive == fact.sensitive &&
            existing.confidence == fact.confidence &&
            !existing.unsupported) {
          continue;
        }
        await box.put(
          _rowKey(box, scope, fact.id),
          MemoryFact.fromMap({
            ...fact.toMap(),
            'addedAt': existing.addedAt,
            'lastUsedAt': existing.lastUsedAt,
            if (pending) 'pending': true,
          }).toMap(),
        );
      } else {
        // L2-099: a new relation is only offered; memory takes it when the
        // person keeps it ([approveDerived]).
        await box.put(
          _rowKey(box, scope, fact.id),
          MemoryFact.fromMap({...fact.toMap(), 'pending': true}).toMap(),
        );
      }
      changes++;
    }
    // Mezar taşı (kullanıcı reddi) burada silinmez: ilişki geçici olarak
    // kapı dışına düşüp sonra geri gelirse reddedilen olgu yeniden
    // yazılmasın. Süresi dolan mezar taşı içeriksiz işarete döner (YENİ-61c).
    // L2-099: a relation the numbers no longer carry: an offer nobody kept
    // goes (it was never memory); a kept one stays, marked, and is not used.
    for (final raw in _mine(box, scope).values.toList()) {
      if (raw['derivedKey'] == null || keep.contains(raw['id'])) continue;
      final f = MemoryFact.fromMap(raw);
      if (f.deleted || (hold?.call(f) ?? false) || f.unsupported) continue;
      if (f.pending) {
        await box.delete(_rowKey(box, scope, f.id));
        await _forgotten(scope, f.id);
      } else {
        await box.put(
          _rowKey(box, scope, f.id),
          f.copyWith(unsupported: true).toMap(),
        );
      }
      changes++;
    }
    return changes;
  });

  /// L2-099: the person keeps an offered relation; from now on it is memory.
  /// False when there is no such offer (kept already, rejected, gone).
  Future<bool> approveDerived(String id) => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return false;
    await _adoptLegacy(box, scope);
    final raw = box.get(_rowKey(box, scope, id));
    if (raw == null) return false;
    final f = MemoryFact.fromMap(raw);
    if (!f.isDerived || f.deleted || !f.pending) return false;
    await box.put(_rowKey(box, scope, id), f.copyWith(pending: false).toMap());
    // Kept, it counts like every other fact under [maxFacts].
    await _maybeEvict(box, scope, keepId: id);
    return true;
  });

  /// L2-099: ids of every derived row stored here, also rejected ones. The
  /// derivation lets these through its limit, so new offers never push a
  /// relation the person already decided on out of the list.
  Set<String> decidedDerivedIds() {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return const {};
    return {
      for (final raw in _mine(box, scope).values)
        if (raw['derivedKey'] != null && raw['pending'] != true)
          raw['id'] as String,
    };
  }

  /// Bir kategori kapatılınca o kategorinin türetilmiş olguları hemen ve
  /// kalıcı silinir (kategori kapalıyken yeniden türetilmez).
  Future<int> removeDerivedWithSensitive(String sensitive) => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return 0;
    await _adoptLegacy(box, scope);
    // YENİ-61c: gizlilik önce. Kapatılan hassas kategorinin reddedilmiş
    // olguları da iz bırakmadan silinir (işarete çevrilmez: anahtar metrik
    // adlarını taşır); kategori yeniden açılırsa reddedilen içgörü dönebilir.
    final ids = [
      for (final raw in _mine(box, scope).values)
        if (raw['derivedKey'] != null && raw['sensitive'] == sensitive)
          raw['id'],
    ];
    for (final id in ids) {
      await box.delete(_rowKey(box, scope, id as String));
      await _forgotten(scope, id);
    }
    return ids.length;
  });

  /// "Hepsini sıfırla": bütün etkin olgular silinir. Kullanıcı olguları
  /// mevcut soft-delete düzeniyle; türetilmiş olgular mezar taşıyla
  /// işaretlenir ki aynı içgörü kendiliğinden geri gelmesin.
  Future<int> resetAll() => _serial(() async {
    final box = _box();
    final scope = _scope();
    if (box == null || !box.isOpen || scope == null) return 0;
    await _adoptLegacy(box, scope);
    var n = 0;
    for (final fact in _activeFacts(box, scope)) {
      await box.put(_rowKey(box, scope, fact.id), _tombstone(fact).toMap());
      n++;
    }
    return n;
  });

  /// Convenience text block ready to drop into a Gemini system prompt.
  /// Returns empty string when no facts are stored — keeps the prompt clean.
  Future<String> promptContextBlock() async {
    final facts = await topForPrompt();
    _lifetime.checkCurrent();
    if (facts.isEmpty) return '';
    final lines = facts.map((f) => '- ${f.content}').join('\n');
    return '\n\nUSER MEMORY (long-term facts):\n$lines\n';
  }

  Future<void> _maybeEvict(
    Box<Map> box,
    String scope, {
    required String keepId,
  }) async {
    // L2-099: offers are not memory; they never push a kept fact out.
    final active = [
      for (final f in _activeFacts(box, scope))
        if (!f.pending) f,
    ];
    final excess = active.length - maxFacts;
    if (excess <= 0) return;
    // A prior failed eviction may have left overflow. Keep this confirmed
    // new fact and evict enough least-used old candidates to restore the cap.
    final candidates = active.reversed.where((fact) => fact.id != keepId);
    for (final candidate in candidates.take(excess)) {
      // Not a user rejection: purged after the window, may be derived again.
      await box.put(
        _rowKey(box, scope, candidate.id),
        _tombstone(candidate).copyWith(evicted: true).toMap(),
      );
    }
  }
}

/// Riverpod surface used by UI screens.
final memoryFactsServiceProvider = Provider<MemoryFactsService>((_) {
  return MemoryFactsService();
});

final memoryFactsProvider =
    StateNotifierProvider<MemoryFactsNotifier, List<MemoryFact>>((ref) {
      // YENI-80a: the list and the notifier's pending-delete sets belong to
      // one account. An account switch rebuilds the notifier, so the facts of
      // the previous account never stay in memory or on screen.
      void onScopeChange() => ref.invalidateSelf();
      ScopeService.changes.addListener(onScopeChange);
      ref.onDispose(() => ScopeService.changes.removeListener(onScopeChange));
      return MemoryFactsNotifier(ref.read(memoryFactsServiceProvider));
    });

class MemoryFactsNotifier extends StateNotifier<List<MemoryFact>> {
  MemoryFactsNotifier(this._service) : super(_service.all());

  final MemoryFactsService _service;
  // Hive can expose a provisional in-memory write before its Future settles.
  // Keep unconfirmed delete rows across other successful mutations/refreshes.
  final _unconfirmedDeletes = <String, MemoryFact>{};
  final _confirmedDeletedIds = <String>{};

  void _applySnapshot(List<MemoryFact> snapshot) {
    final byId = {
      for (final fact in snapshot)
        if (!_confirmedDeletedIds.contains(fact.id)) fact.id: fact,
    };
    for (final fact in _unconfirmedDeletes.values) {
      byId.putIfAbsent(fact.id, () => fact);
    }
    state = byId.values.toList();
  }

  Future<void> refresh() async {
    if (!mounted) return;
    final snapshot = _service.snapshotIfAvailable();
    if (snapshot != null) _applySnapshot(snapshot);
  }

  /// v2 L-029(a) — [confidence] artık çağırandan gelir: gerçek sınıflandırma
  /// varsa modelin skoru, yoksa 1.0 (kullanıcının kendi beyanı kesindir).
  Future<void> add(
    String content, {
    String? category,
    double confidence = 1.0,
  }) async {
    final fact = await _service.add(
      content: content,
      category: category,
      confidence: confidence,
    );
    if (!mounted) return;
    _applySnapshot(
      _service.snapshotIfAvailable() ??
          [fact, ...state.where((existing) => existing.id != fact.id)],
    );
  }

  /// v2 L-087: sonuç çağırana taşınır — KVKK silme talebi sahte onaya
  /// dönmesin (kutu kapalıyken sessizce "başarılı" görünüyordu).
  @useResult
  Future<bool> delete(String id) async {
    if (mounted) {
      for (final fact in state) {
        if (fact.id == id) _unconfirmedDeletes[id] = fact;
      }
    }
    final ok = await _service.delete(id);
    if (ok && mounted) {
      _unconfirmedDeletes.remove(id);
      // IDs are immutable UUIDs; a late earlier merge must not resurrect one.
      _confirmedDeletedIds.add(id);
      state = state.where((fact) => fact.id != id).toList();
    }
    return ok;
  }

  Future<void> edit(String id, String newContent) async {
    await _service.edit(id, newContent);
    await refresh();
  }
}
