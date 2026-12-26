/// L2-065 — one reading of a picked photo: pick, read (again with a crop),
/// let go.
///
/// The photo follows the strict rule of the chat photo, the temporary
/// chat's: nothing of it is kept. It stays the picker's scratch copy (swept
/// at the next start when a cut of the app leaves it), it is never moved to
/// the chat's held folder (that folder keeps a photo only together with a
/// chat draft that shows it again; here no draft exists, so a held copy
/// would outlive every sweep), and [release] deletes it as soon as the
/// screen is left, whatever the result. A file of the person (the macOS
/// picker gives the original) is never deleted.
///
/// An account switch or a wipe while the picker or the reading runs drops
/// the photo and the answer: the text of one account never shows in the
/// next one's screen.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'dart:async' show unawaited;

import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';

enum ImageTextPick { picked, cancelled, unavailable, dropped }

/// Opens the photo library ([gallery]) or the camera; the path of the
/// picked photo, or null (cancelled, no permission).
typedef ImageTextPhotoPicker =
    Future<String?> Function({required bool gallery});

class ImageTextSession {
  ImageTextSession({
    required ImageTextPhotoPicker photos,
    required ImageTextReader reader,
    required String Function() owner,
    Future<void> Function(String path)? release,
    bool Function()? wiping,
  }) : _photos = photos,
       _reader = reader,
       _owner = owner,
       _release = release ?? AppTempFiles.deleteAfterUse,
       _wiping = wiping ?? (() => BackupLifecycle.isWiping);

  final ImageTextPhotoPicker _photos;
  final ImageTextReader _reader;
  final String Function() _owner;
  final Future<void> Function(String path) _release;
  final bool Function() _wiping;

  String? _path;
  String? _ownerAtPick;
  int _turn = 0;
  int _reading = 0;
  bool _closed = false;

  /// The photo being read, or null.
  String? get photoPath => _path;

  bool get available => _reader.available;

  bool get latinOnly => _reader.latinOnly;

  bool _stillSame(String owner) => owner == _owner() && !_wiping();

  /// True while the photo on screen and its text still belong to the
  /// signed-in account (checked again before the text is used).
  bool get stillOwned {
    final owner = _ownerAtPick;
    return owner != null && _stillSame(owner);
  }

  /// Asks for a photo. The one read before is let go first. On a phone
  /// that cannot read, no photo is asked for at all.
  Future<ImageTextPick> pick({required bool gallery}) async {
    if (!_reader.available) return ImageTextPick.unavailable;
    if (_closed) return ImageTextPick.dropped;
    await release();
    // Closed while the last photo was let go: no picker any more.
    if (_closed) return ImageTextPick.dropped;
    final turn = ++_turn;
    final owner = _owner();
    final String? path;
    try {
      path = await _photos(gallery: gallery);
    } catch (_) {
      return ImageTextPick.cancelled;
    }
    if (path == null) return ImageTextPick.cancelled;
    if (_closed || turn != _turn || !_stillSame(owner)) {
      await _release(path);
      return ImageTextPick.dropped;
    }
    _path = path;
    _ownerAtPick = owner;
    return ImageTextPick.picked;
  }

  /// Reads the photo, or the part [crop] of it. Null when the answer no
  /// longer belongs on screen (released, another photo, another account);
  /// the photo is then let go.
  Future<ImageTextResult?> read({
    ImageTextCrop crop = ImageTextCrop.whole,
  }) async {
    final path = _path;
    final owner = _ownerAtPick;
    if (path == null || owner == null) return null;
    final turn = _turn;
    ImageTextResult result;
    _reading++;
    try {
      result = await _reader.read(path, crop: crop);
    } catch (_) {
      result = const ImageTextFailed();
    } finally {
      _reading--;
    }
    if (turn != _turn) return null;
    if (!_stillSame(owner)) {
      await release();
      return null;
    }
    return result;
  }

  /// The screen is gone: the photo is let go, and a picker still open
  /// gives its photo straight back to [release].
  Future<void> close() {
    _closed = true;
    return release();
  }

  /// Lets the photo go (deleted when it is the app's own copy) and ends a
  /// reading that still runs.
  Future<void> release() async {
    final path = _path;
    _path = null;
    _ownerAtPick = null;
    _turn++;
    if (_reading > 0) unawaited(_reader.cancel());
    if (path != null) await _release(path);
  }
}
