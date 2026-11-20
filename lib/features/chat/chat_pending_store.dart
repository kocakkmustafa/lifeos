import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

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
  });

  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    'at': createdAt.toIso8601String(),
  };

  static ChatPendingNote? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final text = raw['text'];
    final at = DateTime.tryParse('${raw['at']}');
    if (id is! String || text is! String || at == null || text.isEmpty) {
      return null;
    }
    return ChatPendingNote(id: id, text: text, createdAt: at);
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
    final value = notes.isEmpty
        ? null
        : jsonEncode([for (final n in notes) n.toJson()]);
    final k = key;
    await _write(k, value);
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
  List<ChatPendingNote> build() => ref.read(chatPendingStoreProvider).load();

  /// true: depoya yazıldı ve geri okundu.
  Future<bool> add(String text, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final next = [
      ...state,
      ChatPendingNote(
        id: '${at.microsecondsSinceEpoch}-${state.length}',
        text: text,
        createdAt: at,
      ),
    ];
    final capped = next.length > ChatPendingStore.maxNotes
        ? next.sublist(next.length - ChatPendingStore.maxNotes)
        : next;
    final ok = await ref.read(chatPendingStoreProvider).save(capped);
    if (ok) state = capped;
    return ok;
  }

  Future<void> remove(String id) async {
    final next = [
      for (final n in state)
        if (n.id != id) n,
    ];
    if (await ref.read(chatPendingStoreProvider).save(next)) state = next;
  }
}
