import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';

/// Hesap/kapsam değişiminde ve açık silmede [clear] çağrılır.
void _clearWithOwner(Ref ref, void Function() clear) {
  BackupLifecycle.erasureChanges.addListener(clear);
  ref.onDispose(() => BackupLifecycle.erasureChanges.removeListener(clear));
  var revision = BackupLifecycle.revision;
  void ownerChanged() {
    if (revision == BackupLifecycle.revision) return;
    revision = BackupLifecycle.revision;
    clear();
  }

  BackupLifecycle.changes.addListener(ownerChanged);
  ref.onDispose(() => BackupLifecycle.changes.removeListener(ownerChanged));
}

/// LIFE-UI-12: sohbet giriş alanındaki yarım taslak. Sohbet sayfası rotadan
/// çıkınca (sekme/ekran değişimi) kaybolmasın diye YALNIZ bellekte tutulur;
/// diske yazılmaz. Hesap/kapsam değişimi ve açık silme taslağı boşaltır
/// (sohbet bağlı olmasa da): taslak sonraki hesaba sızmaz.
class ChatDraft extends Notifier<String> {
  @override
  String build() {
    _clearWithOwner(ref, () => state = '');
    return '';
  }

  void set(String text) {
    if (text != state) state = text;
  }
}

final chatDraftProvider = NotifierProvider<ChatDraft, String>(ChatDraft.new);

/// L2-036-R1: günü yanıt bekleyen kayıt türleri. Taslakla aynı ömürdedir:
/// sohbetten çıkıp dönünce taslakla birlikte geri gelir, diske yazılmaz.
class ChatOpenDays extends Notifier<Set<CandidateKind>> {
  @override
  Set<CandidateKind> build() {
    _clearWithOwner(ref, () => state = const {});
    return const {};
  }

  void set(Set<CandidateKind> kinds) => state = kinds;
}

final chatOpenDaysProvider = NotifierProvider<ChatOpenDays, Set<CandidateKind>>(
  ChatOpenDays.new,
);
