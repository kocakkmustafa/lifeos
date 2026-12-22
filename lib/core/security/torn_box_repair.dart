import 'dart:io';

import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// L2-025: son yazımı yarım kalmış kutunun onarımı.
///
/// Hive bir kutuyu satır satır sona ekler; uygulama yazarken öldürülürse yalnız
/// SON satır yarım kalabilir. `crashRecovery: false` böyle bir kutuyu hiç
/// açmaz ve kullanıcı, önceki bütün satırlar okunurken yıkıcı sıfırlamaya
/// yönlendirilirdi. Hive'ın kendi kurtarması ise ilk okunamayan satırdan
/// sonrasını (sağlam satırlar dahil) sormadan atar; bu yüzden açılmaz.
///
/// Burada dosya ancak şunların HEPSİ doğruysa kısaltılır:
///   • ilk satır ve kopuş yerine kadarki her satır [keyCrc] ile sağlam,
///   • kopuştan sonrası tek bir yarım satır ya da yalnız sıfır bayt,
///   • onun içinde sağlam başka satır yok (uzunluğu bozulmuş orta satır değil),
///   • dosyanın tam kopyası (`<ad>.hive.torn`) diske yazıldı.
/// Kopya, kutu bir sonraki açılışta baştan sona sağlam bulununca silinir.
abstract final class TornBoxRepair {
  static const String suffix = '.torn';
  static const _le = Endian.little;

  static File copyOf(File file) => File('${file.path}$suffix');

  /// [file] onarıldıysa true. Anahtar denetimi çağırandadır; yine de ilk satırı
  /// [keyCrc] ile doğrulanmayan dosyaya dokunulmaz.
  static bool run(File file, int keyCrc) {
    if (!file.existsSync()) return false;
    final bytes = file.readAsBytesSync();
    final copy = copyOf(file);
    final end = _headerEnd(bytes);
    if (end == bytes.length) {
      if (end > 0 && copy.existsSync() && _allValid(bytes, end, keyCrc)) {
        copy.deleteSync();
      }
      return false;
    }
    if (end == 0 || !_allValid(bytes, end, keyCrc)) return false;
    final tail = Uint8List.sublistView(bytes, end);
    if (!_isIncompleteRow(tail) || _containsRow(tail, keyCrc)) return false;

    final pending = File('${copy.path}.tmp')
      ..writeAsBytesSync(bytes, flush: true);
    pending.renameSync(copy.path);
    final raf = file.openSync(mode: FileMode.append);
    try {
      raf
        ..truncateSync(end)
        ..flushSync();
    } finally {
      raf.closeSync();
    }
    debugPrint(
      'TornBoxRepair: ${p.basename(file.path)}: '
      '${tail.length} incomplete bytes dropped, copy kept',
    );
    return true;
  }

  /// Silme yolları: kopya, silinen hesabın satırlarını da taşır.
  static Future<void> deleteCopies(String? directory) async {
    if (directory == null) return;
    final dir = Directory(directory);
    if (!dir.existsSync()) return;
    for (final file in dir.listSync(followLinks: false).whereType<File>()) {
      final name = p.basename(file.path);
      if (name.endsWith('.hive$suffix') || name.endsWith('.hive$suffix.tmp')) {
        file.deleteSync();
      }
    }
  }

  /// Satır uzunlukları izlenerek ulaşılan son tam satırın sonu.
  static int _headerEnd(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    var at = 0;
    while (at + 4 <= bytes.length) {
      final size = data.getUint32(at, _le);
      if (size < 8 || size > bytes.length - at) break;
      at += size;
    }
    return at;
  }

  static bool _allValid(Uint8List bytes, int end, int keyCrc) {
    final data = ByteData.sublistView(bytes);
    for (var at = 0; at < end;) {
      final size = data.getUint32(at, _le);
      if (!_isRow(bytes, at, size, keyCrc)) return false;
      at += size;
    }
    return true;
  }

  static bool _isRow(Uint8List bytes, int at, int size, int keyCrc) =>
      getCrc32(Uint8List.sublistView(bytes, at, at + size - 4), keyCrc) ==
      ByteData.sublistView(bytes).getUint32(at + size - 4, _le);

  /// Uzunluğu dosyayı aşan (ya da uzunluğu bile yazılamamış) satır; ya da güç
  /// kesintisinde yalnız uzatılmış, yazılamamış (sıfır) alan.
  static bool _isIncompleteRow(Uint8List tail) =>
      tail.length < 4 ||
      ByteData.sublistView(tail).getUint32(0, _le) > tail.length ||
      tail.every((byte) => byte == 0);

  static bool _containsRow(Uint8List tail, int keyCrc) {
    final data = ByteData.sublistView(tail);
    for (var at = 1; at + 8 <= tail.length; at++) {
      final size = data.getUint32(at, _le);
      if (size >= 8 &&
          size <= tail.length - at &&
          _isRow(tail, at, size, keyCrc)) {
        return true;
      }
    }
    return false;
  }
}
