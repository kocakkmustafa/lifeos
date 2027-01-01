import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

/// Yapay zekâ kapalıyken yazılan not (tuval D2). Yalnız cihazda, MEVCUT şifreli
/// Hive `secure_settings` kutusunda saklanır; ağ çağrısı yoktur, yeni şema ya
/// da Drift tablosu yoktur. Kutu hesap bağımsız olduğundan anahtar hesap
/// kapsamına bağlıdır (`chat_pending_notes_v1::<scope>`): başka hesap ya da
/// misafir bu notları görmez. Kutu hesap silmede BÜTÜN OLARAK silinmez (cihaz
/// ayarları kalır); `HiveService.clearScopeData` yalnız silinen kapsamın
/// anahtarını ve eski kapsamsız `chat_pending_notes_v1` anahtarını siler.
class ChatPendingNote {
  const ChatPendingNote({
    required this.id,
    required this.text,
    required this.createdAt,
    this.startedAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  /// L2-054: set and stored BEFORE the note's records are written, removed
  /// with the note when the write finished. A note that still has it after a
  /// restart may already be saved: it is not written again by itself; the
  /// person sends it again or deletes it.
  final DateTime? startedAt;

  ChatPendingNote withStarted(DateTime? at) =>
      ChatPendingNote(id: id, text: text, createdAt: createdAt, startedAt: at);

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'at': createdAt.toIso8601String(),
    if (startedAt != null) 'started': startedAt!.toIso8601String(),
  };

  static ChatPendingNote? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final text = raw['text'];
    final at = DateTime.tryParse('${raw['at']}');
    if (id is! String || text is! String || at == null || text.isEmpty) {
      return null;
    }
    final started = raw['started'];
    return ChatPendingNote(
      id: id,
      text: text,
      createdAt: at,
      // A mark that cannot be read counts as set: never a second write.
      startedAt: started == null
          ? null
          : DateTime.tryParse('$started') ?? DateTime(0),
    );
  }
}

class ChatPendingStore {
  ChatPendingStore({
    Object? Function(String key)? read,
    Future<void> Function(String key, Object? value)? write,
    String Function()? scope,
  }) : _read = read ?? HiveService.readSecureSetting,
       _write = write ?? HiveService.writeSecureSetting,
       _scope = scope ?? ScopeService.currentScope;

  static const baseKey = HiveService.chatPendingNotesBaseKey;

  /// Geçerli hesabın anahtarı (okuma/yazma anında hesaplanır).
  String get key => '$baseKey::${_scope()}';
  static const maxNotes = 100;

  final Object? Function(String key) _read;
  final Future<void> Function(String key, Object? value) _write;
  final String Function() _scope;

  List<ChatPendingNote> load() {
    final raw = _read(key);
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [for (final item in list) ?ChatPendingNote.fromJson(item)];
    } catch (_) {
      return const [];
    }
  }

  /// Yazar ve geri okuyarak doğrular (`writeSecureSetting` hatayı yutar);
  /// yazılamadıysa false → sohbet "saklandı" demez.
  Future<bool> save(List<ChatPendingNote> notes) async {
    // L2-056: data is being erased: nothing is written back under it.
    if (BackupLifecycle.isWiping) return false;
    final value = notes.isEmpty
        ? null
        : jsonEncode([for (final n in notes) n.toJson()]);
    final k = key;
    final owner = RecordErasureHook.ownerRefOfScope(_scope());
    final was = _read(k);
    if (value == null && was != null) {
      await RecordErasureHook.left('hive/secure_settings', k, owner);
    }
    await _write(k, value);
    if (value != null && was == null) {
      await RecordErasureHook.back('hive/secure_settings', k, owner);
    }
    final back = _read(k);
    return value == null ? back == null : back == value;
  }
}

final chatPendingStoreProvider = Provider<ChatPendingStore>(
  (ref) => ChatPendingStore(),
);

/// Bekleyen notlar. autoDispose: sohbet her açıldığında depodan taze okunur.
final chatPendingNotesProvider =
    NotifierProvider.autoDispose<ChatPendingNotes, List<ChatPendingNote>>(
      ChatPendingNotes.new,
    );

class ChatPendingNotes extends Notifier<List<ChatPendingNote>> {
  @override
  List<ChatPendingNote> build() {
    // L2-054: another account never sees, nor overwrites, these notes: the
    // list is read again from the store of the new scope.
    void reload() => ref.invalidateSelf();
    ScopeService.changes.addListener(reload);
    ref.onDispose(() => ScopeService.changes.removeListener(reload));
    return _stored();
  }

  /// The notes of the scope of now, as stored (every change starts from
  /// them, never from a list read for another account).
  List<ChatPendingNote> _stored() => ref.read(chatPendingStoreProvider).load();

  /// true: depoya yazıldı ve geri okundu.
  /// L2-056: [id] and [startedAt] move a raw draft that may already be
  /// saved in with its mark; a note with that id already stored is kept as
  /// it is (true).
  Future<bool> add(
    String text, {
    DateTime? now,
    String? id,
    DateTime? startedAt,
  }) async {
    final at = now ?? DateTime.now();
    final cur = _stored();
    if (id != null && cur.any((n) => n.id == id)) return true;
    final next = [
      ...cur,
      ChatPendingNote(
        id: id ?? '${at.microsecondsSinceEpoch}-${cur.length}',
        text: text,
        createdAt: at,
        startedAt: startedAt,
      ),
    ];
    final capped = next.length > ChatPendingStore.maxNotes
        ? next.sublist(next.length - ChatPendingStore.maxNotes)
        : next;
    final ok = await ref.read(chatPendingStoreProvider).save(capped);
    if (ok) state = capped;
    return ok;
  }

  /// L2-054: marks note [id] as being written ([on]) or not; true only when
  /// the store holds the new mark (read back). The write starts only after
  /// true.
  /// A note already marked is refused ([on] true) unless [again]: the
  /// person sent it again after "may already be saved".
  Future<bool> markStarted(
    String id, {
    bool on = true,
    bool again = false,
    DateTime? now,
  }) async {
    final stored = _stored();
    final cur = stored.where((n) => n.id == id).firstOrNull;
    if (cur == null) return false;
    if (on && cur.startedAt != null && !again) return false;
    final at = now ?? DateTime.now();
    final next = [
      for (final n in stored)
        if (n.id == id) n.withStarted(on ? at : null) else n,
    ];
    final ok = await ref.read(chatPendingStoreProvider).save(next);
    if (ok) state = next;
    return ok;
  }

  Future<void> remove(String id) async {
    final next = [
      for (final n in _stored())
        if (n.id != id) n,
    ];
    if (await ref.read(chatPendingStoreProvider).save(next)) state = next;
  }
}
