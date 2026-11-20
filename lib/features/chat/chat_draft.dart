import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// LIFE-UI-12: sohbet giriş alanındaki yarım taslak. Sohbet sayfası rotadan
/// çıkınca (sekme/ekran değişimi) kaybolmasın diye YALNIZ bellekte tutulur;
/// diske yazılmaz. Hesap/kapsam değişimi ve açık silme taslağı boşaltır
/// (sohbet bağlı olmasa da): taslak sonraki hesaba sızmaz.
class ChatDraft extends Notifier<String> {
  @override
  String build() {
    void erased() => state = '';
    BackupLifecycle.erasureChanges.addListener(erased);
    ref.onDispose(() => BackupLifecycle.erasureChanges.removeListener(erased));
    var revision = BackupLifecycle.revision;
    void ownerChanged() {
      if (revision == BackupLifecycle.revision) return;
      revision = BackupLifecycle.revision;
      state = '';
    }

    BackupLifecycle.changes.addListener(ownerChanged);
    ref.onDispose(() => BackupLifecycle.changes.removeListener(ownerChanged));
    return '';
  }

  void set(String text) {
    if (text != state) state = text;
  }
}

final chatDraftProvider = NotifierProvider<ChatDraft, String>(ChatDraft.new);
