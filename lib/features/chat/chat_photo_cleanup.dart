import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Sohbette gösterilen fotoğraf KOPYASINI siler. Yalnız uygulamanın geçici
/// klasörlerindeki dosyaya dokunur: seçici özgün dosyayı verdiyse (masaüstü)
/// kullanıcının fotoğrafı silinmez. Hata sessiz geçer; dosya işletim
/// sisteminin geçici klasöründe kalır.
Future<void> deletePickedPhoto(String path) async {
  try {
    final roots = [Directory.systemTemp.path];
    try {
      roots.add((await getTemporaryDirectory()).path);
    } catch (_) {
      // Eklenti yoksa yalnız sistem geçici klasörü bilinir.
    }
    final file = File(path);
    if (!await file.exists()) return;
    final real = await file.resolveSymbolicLinks();
    for (final root in roots) {
      final dir = Directory(root);
      if (await dir.exists() &&
          p.isWithin(await dir.resolveSymbolicLinks(), real)) {
        await file.delete();
        return;
      }
    }
  } catch (_) {
    // Silinemeyen kopya sohbeti düşürmez.
  }
}
