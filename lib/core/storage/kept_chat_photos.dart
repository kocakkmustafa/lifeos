import 'dart:convert';
import 'dart:io';

import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// L2-056: which kept chat photo goes when the data of ONE person is erased.
///
/// A file in the held folder ([AppTempFiles.chatDraftFolder]) names no owner;
/// the raw draft that holds it does (`chat_raw_drafts_v1::<scope>`, its file
/// name in `f`). So the photos of the erased person go by the names of their
/// drafts, then every file that no draft left names. While a draft entry of
/// somebody else cannot be read, only the first part is done and the rest is
/// asked for again at the next start.
///
/// Nothing here throws: a file that stays is remembered
/// ([AppTempFiles.chatPhotosLeft]) and never makes an erase fail.
abstract final class KeptChatPhotos {
  /// Before the drafts of [scope] go: deletes the photos they name. A cut
  /// after this leaves the drafts, so the erase that is run again finds them.
  static Future<void> eraseOf(String scope, {Directory? cacheDir}) async {
    final own = _namesIn(HiveService.chatRawDraftsKeyFor(scope));
    final left = {...?await AppTempFiles.chatPhotosLeft(), ...?own};
    // First, so that a cut before [finish] is made up for at the next start.
    await AppTempFiles.rememberChatPhotos(left);
    await AppTempFiles.deleteChatPhotos(left.contains, cacheDir: cacheDir);
  }

  /// After the drafts of the erased person went: deletes what was not
  /// deleted yet and every file no draft names.
  static Future<void> finish({Directory? cacheDir}) async {
    final left = await AppTempFiles.chatPhotosLeft() ?? const <String>{};
    final (:named, :whole) = _draftsLeft();
    bool goes(String name) =>
        !named.contains(name) && (whole || left.contains(name));
    final stays = await AppTempFiles.deleteChatPhotos(goes, cacheDir: cacheDir);
    await AppTempFiles.rememberChatPhotos(
      whole && stays != null && stays.isEmpty
          ? null
          : (stays == null ? left : left.intersection(stays)),
    );
  }

  /// At start, once the drafts can be read: what an earlier erase left.
  static Future<void> finishAtStart() async {
    if (await AppTempFiles.chatPhotosLeft() != null) await finish();
  }

  /// The file names every stored draft holds; [whole] is false when an entry
  /// (or the store itself) cannot be read.
  static ({Set<String> named, bool whole}) _draftsLeft() {
    if (!HiveService.isSecureSettingsOpen) {
      return (named: const {}, whole: !HiveService.secureSettingsOnDisk);
    }
    final named = <String>{};
    var whole = true;
    final prefix = HiveService.chatRawDraftsKeyFor('');
    for (final key in HiveService.secureSettingKeys) {
      if (!key.startsWith(prefix)) continue;
      final names = _namesIn(key);
      names == null ? whole = false : named.addAll(names);
    }
    return (named: named, whole: whole);
  }

  /// The file names in one entry (`RawDraftState.toJson`), null when it is
  /// not what the chat writes. Stricter than the chat, which shows what it
  /// can: here a part that is not understood may name a photo.
  static Set<String>? _namesIn(String key) {
    final raw = HiveService.readSecureSetting(key);
    if (raw == null) return const {};
    try {
      final drafts = (jsonDecode(raw as String) as Map)['d'] as List;
      return {
        for (final d in drafts)
          if ((d as Map)['f'] case final Object file) file as String,
      };
    } catch (_) {
      return null;
    }
  }
}
