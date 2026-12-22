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

/// Günü yanıt bekleyenler: kayıt türleri ve tahlil adları.
typedef OpenDays = ({Set<CandidateKind> kinds, Set<String> labs});

const _noOpenDays = (kinds: <CandidateKind>{}, labs: <String>{});

/// Günü yanıt bekleyen kayıtlar. Taslakla aynı ömürdedir:
/// sohbetten çıkıp dönünce taslakla birlikte geri gelir, diske yazılmaz.
class ChatOpenDays extends Notifier<OpenDays> {
  @override
  OpenDays build() {
    _clearWithOwner(ref, clear);
    return _noOpenDays;
  }

  void clear() => state = _noOpenDays;

  /// [answered] günleri belli oldu, [asked] günleri soruluyor.
  void kinds({
    Set<CandidateKind> answered = const {},
    Set<CandidateKind> asked = const {},
  }) => state = (
    kinds: {...state.kinds.difference(answered), ...asked},
    labs: state.labs,
  );

  void labs({Set<String> answered = const {}, Set<String> asked = const {}}) =>
      state = (
        kinds: state.kinds,
        labs: {...state.labs.difference(answered), ...asked},
      );
}

final chatOpenDaysProvider = NotifierProvider<ChatOpenDays, OpenDays>(
  ChatOpenDays.new,
);
