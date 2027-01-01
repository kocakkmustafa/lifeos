import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// L2-056 — raw drafts of the chat: what the person gave that is not worked
/// off yet survives a cut of the app and is worked off once, in the account
/// it was given in.
///
/// Kept only on the device, in the encrypted `secure_settings` box under one
/// key per scope (`chat_raw_drafts_v1::<scope>`); account erasure removes it
/// with its scope (`HiveService.clearScopeData`). Nothing goes to the network.
enum RawDraftOrigin { typed, voice, photo }

/// One input. A sent text stays until every card of it is settled; a chosen
/// photo until the chat lets it go.
class RawDraft {
  const RawDraft({
    required this.id,
    required this.origin,
    required this.ownerRef,
    required this.at,
    this.text = '',
    this.file,
    this.startedAt,
  });

  final String id;
  final RawDraftOrigin origin;

  /// The owner the input was given for (taken once, at send or pick).
  final String ownerRef;
  final DateTime at;

  /// Typed or spoken text, trimmed; '' for a photo.
  final String text;

  /// A photo: its file name in the held chat folder (never a full path).
  final String? file;

  /// Stored BEFORE a card of this input writes. A draft that still has it
  /// after a cut may already be saved: it is never worked off again by
  /// itself (the person sends it again or deletes it).
  final DateTime? startedAt;

  RawDraft withStarted(DateTime? on) => RawDraft(
    id: id,
    origin: origin,
    ownerRef: ownerRef,
    at: at,
    text: text,
    file: file,
    startedAt: on,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'o': origin.name,
    'w': ownerRef,
    'at': at.toIso8601String(),
    if (text.isNotEmpty) 't': text,
    if (file != null) 'f': file,
    if (startedAt != null) 's': startedAt!.toIso8601String(),
  };

  static RawDraft? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final owner = raw['w'];
    final at = DateTime.tryParse('${raw['at']}');
    final origin = RawDraftOrigin.values
        .where((o) => o.name == raw['o'])
        .firstOrNull;
    if (id is! String || id.isEmpty || owner is! String || owner.isEmpty) {
      return null;
    }
    if (at == null || origin == null) return null;
    final text = raw['t'] is String ? raw['t'] as String : '';
    final file = raw['f'] is String ? raw['f'] as String : null;
    if (origin == RawDraftOrigin.photo ? file == null : text.isEmpty) {
      return null;
    }
    final started = raw['s'];
    return RawDraft(
      id: id,
      origin: origin,
      ownerRef: owner,
      at: at,
      text: text,
      file: file,
      // A mark that cannot be read counts as set: never a second write.
      startedAt: started == null
          ? null
          : DateTime.tryParse('$started') ?? DateTime(0),
    );
  }
}

/// Everything kept for one scope.
class RawDraftState {
  const RawDraftState({
    this.drafts = const [],
    this.composer = '',
    this.composerVoice = false,
    this.strip = const [],
  });

  final List<RawDraft> drafts;

  /// The text being written in the field, not sent yet.
  final String composer;

  /// Words of [composer] came from dictation.
  final bool composerVoice;

  /// The answers of the confirm strip ([ConfirmStrip.log]).
  final List<Map<String, Object?>> strip;

  bool get isEmpty => drafts.isEmpty && composer.isEmpty && strip.isEmpty;

  RawDraftState copyWith({
    List<RawDraft>? drafts,
    String? composer,
    bool? composerVoice,
    List<Map<String, Object?>>? strip,
  }) => RawDraftState(
    drafts: drafts ?? this.drafts,
    composer: composer ?? this.composer,
    composerVoice: composerVoice ?? this.composerVoice,
    strip: strip ?? this.strip,
  );

  Map<String, Object?> toJson() => {
    'd': [for (final d in drafts) d.toJson()],
    if (composer.isNotEmpty) 'c': composer,
    if (composer.isNotEmpty && composerVoice) 'v': true,
    if (strip.isNotEmpty) 'k': strip,
  };

  static RawDraftState fromJson(Object? raw) {
    if (raw is! Map) return const RawDraftState();
    final d = raw['d'];
    final k = raw['k'];
    final c = raw['c'];
    return RawDraftState(
      drafts: d is List ? [for (final x in d) ?RawDraft.fromJson(x)] : const [],
      composer: c is String ? c : '',
      composerVoice: raw['v'] == true,
      strip: k is List
          ? [
              for (final e in k)
                if (e is Map) Map<String, Object?>.from(e),
            ]
          : const [],
    );
  }
}

class ChatRawDraftStore {
  ChatRawDraftStore({
    Object? Function(String key)? read,
    Future<void> Function(String key, Object? value)? write,
    String Function()? scope,
  }) : _read = read ?? ((key) => _memory[key]),
       _write = write ?? ((key, value) async => _memory[key] = value),
       _scope = scope ?? ScopeService.currentScope;

  static const maxDrafts = 50;
  static final Map<String, Object?> _memory = {};

  final Object? Function(String key) _read;
  final Future<void> Function(String key, Object? value) _write;
  final String Function() _scope;

  /// One change at a time: two changes never read the same old state.
  Future<void> _queue = Future.value();

  String get scopeNow => _scope();

  RawDraftState load({String? scope}) {
    final raw = _read(HiveService.chatRawDraftsKeyFor(scope ?? _scope()));
    if (raw is! String || raw.isEmpty) return const RawDraftState();
    try {
      return RawDraftState.fromJson(jsonDecode(raw));
    } catch (_) {
      return const RawDraftState();
    }
  }

  /// Applies [change] to the state of [scope] (the scope of now when null)
  /// and writes it; true only when the store holds the new state (read
  /// back). [change] returning null changes nothing (true).
  Future<bool> update(
    RawDraftState? Function(RawDraftState cur) change, {
    String? scope,
  }) {
    final s = scope ?? _scope();
    final done = Completer<bool>();
    _queue = _queue.then((_) async {
      try {
        // Data is being erased: nothing is written back under it.
        if (BackupLifecycle.isWiping) return done.complete(false);
        final next = change(load(scope: s));
        if (next == null) return done.complete(true);
        final key = HiveService.chatRawDraftsKeyFor(s);
        final value = next.isEmpty ? null : jsonEncode(next.toJson());
        await _write(key, value);
        final back = _read(key);
        done.complete(value == null ? back == null : back == value);
      } catch (_) {
        done.complete(false);
      }
    });
    return done.future;
  }

  Future<bool> add(RawDraft d, {String? scope}) => update((cur) {
    if (cur.drafts.any((x) => x.id == d.id)) return null;
    final next = [...cur.drafts, d];
    return cur.copyWith(
      drafts: next.length > maxDrafts
          ? next.sublist(next.length - maxDrafts)
          : next,
    );
  }, scope: scope);

  Future<bool> remove(String id, {String? scope}) => update((cur) {
    if (!cur.drafts.any((x) => x.id == id)) return null;
    return cur.copyWith(
      drafts: [
        for (final d in cur.drafts)
          if (d.id != id) d,
      ],
    );
  }, scope: scope);

  /// Marks [id] as being written ([on]) or frees it. A draft already marked
  /// is refused unless [again]; false also when the draft is gone.
  Future<bool> markStarted(
    String id, {
    bool on = true,
    bool again = false,
    DateTime? now,
    String? scope,
  }) async {
    var ok = true;
    final stored = await update((cur) {
      final d = cur.drafts.where((x) => x.id == id).firstOrNull;
      if (d == null || (on && d.startedAt != null && !again)) {
        ok = false;
        return null;
      }
      return cur.copyWith(
        drafts: [
          for (final x in cur.drafts)
            if (x.id == id)
              x.withStarted(on ? (now ?? DateTime.now()) : null)
            else
              x,
        ],
      );
    }, scope: scope);
    return ok && stored;
  }

  Future<bool> setComposer(String text, {bool voice = false, String? scope}) =>
      update((cur) {
        if (cur.composer == text && cur.composerVoice == voice) return null;
        return cur.copyWith(composer: text, composerVoice: voice);
      }, scope: scope);

  Future<bool> setStrip(List<Map<String, Object?>> log, {String? scope}) =>
      update((cur) => cur.copyWith(strip: log), scope: scope);
}

final chatRawDraftStoreProvider = Provider<ChatRawDraftStore>(
  (ref) => ChatRawDraftStore(),
);
