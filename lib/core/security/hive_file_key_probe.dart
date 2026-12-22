import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:hive_ce/hive.dart' show HiveCipher;
import 'package:path/path.dart' as p;

/// Bir kutu dosyasının ilk kaydına göre anahtarın durumu.
enum HiveKeyProbe {
  /// İlk kayıt tam ve bu anahtarla yazılmış.
  matches,

  /// İlk kayıt tam ama bu anahtarla yazılmamış (ya da bozuk).
  mismatch,

  /// İlk kayıt tam ve ŞİFRESİZ yazılmış: anahtar hakkında bir şey söylemez.
  plain,

  /// Kanıt yok: dosya yok, boş ya da ilk kayıt yarım/geçersiz.
  unknown,
}

/// L2-025: kutuyu Hive'a VERMEDEN, salt-okur anahtar denetimi.
///
/// `Hive.openBox` anahtarı ancak dosyalara dokunduktan sonra sınar: `.hivec`
/// dosyasını siler ya da yeniden adlandırır, `.lock` yazar, olmayan kutuyu boş
/// yaratır; kurtarma açıksa dosyayı kısaltır. Burada yalnız ilk kaydın CRC'si
/// okunur (Hive CE bunu anahtarın özetiyle tohumlar); hiçbir şey yazılmaz.
class HiveFileKeyProbe {
  const HiveFileKeyProbe(this.directory);

  final String directory;

  /// Hive'ın açacağı veri dosyası: `.hive`, o yoksa `.hivec`. `.lock` veri
  /// değildir (`Hive.boxExists` onu da "var" sayar).
  File? dataFile(String name) {
    for (final extension in const ['.hive', '.hivec']) {
      final file = File(p.join(directory, '$name$extension'));
      if (file.existsSync()) return file;
    }
    return null;
  }

  /// Klasördeki kutuların adları (`.hive`, `.hivec`).
  Set<String> boxNames() {
    final dir = Directory(directory);
    if (!dir.existsSync()) return const {};
    return {
      for (final file in dir.listSync(followLinks: false).whereType<File>())
        if (const {'.hive', '.hivec'}.contains(p.extension(file.path)))
          p.basenameWithoutExtension(file.path),
    };
  }

  int length(String name) => dataFile(name)?.lengthSync() ?? 0;

  HiveKeyProbe check(String name, HiveCipher cipher) {
    final file = dataFile(name);
    return file == null ? HiveKeyProbe.unknown : checkFile(file, cipher);
  }

  /// [cipher] yoksa yalnız düz/şifreli ayrımı yapılır (`plain`/`mismatch`).
  static HiveKeyProbe checkFile(File file, [HiveCipher? cipher]) {
    final RandomAccessFile raf;
    try {
      raf = file.openSync();
    } on PathNotFoundException {
      return HiveKeyProbe.unknown; // bu arada silindi (tam silme)
    }
    try {
      final total = raf.lengthSync();
      if (total < 4) return HiveKeyProbe.unknown;
      // Kayıt: uzunluk (4 bayt, LE) · içerik · CRC (4 bayt, LE).
      final size = raf.readSync(4).buffer.asByteData().getUint32(0, _le);
      // 8'den kısa kayıt olmaz (ör. güç kesintisinde sıfırla dolan dosya).
      if (size < 8 || size > total) return HiveKeyProbe.unknown;
      raf.setPositionSync(0);
      final frame = raf.readSync(size);
      final stored = ByteData.sublistView(frame).getUint32(size - 4, _le);
      final body = Uint8List.sublistView(frame, 0, size - 4);
      if (cipher != null &&
          getCrc32(body, cipher.calculateKeyCrc()) == stored) {
        return HiveKeyProbe.matches;
      }
      // Düz kutuda Hive CRC'yi 0 ile tohumlar.
      return getCrc32(body) == stored
          ? HiveKeyProbe.plain
          : HiveKeyProbe.mismatch;
    } finally {
      raf.closeSync();
    }
  }

  static const _le = Endian.little;
}
