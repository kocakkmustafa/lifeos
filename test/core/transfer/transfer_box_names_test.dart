import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';

// LIFE-142: dışa aktarma "güvensiz adlı .hive → reddet" kuralı uygulamanın
// GERÇEK kutu adlarını yanlışlıkla taşınamaz bırakmasın. Liste elle tutulmaz:
// koddaki sabit kutu adları taranır; yeni bir kutu güvensiz bir ad alırsa bu
// test kırılır (PR'da fark edilir, kullanıcıda değil).
void main() {
  final declared = RegExp(r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([^'$]+)'");
  final opened = RegExp(r"openBox(?:<[^>]*>)?\(\s*'([^'$]+)'");

  Set<String> collect() {
    final names = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('lib/core/transfer/')) continue;
      final text = f.readAsStringSync();
      for (final m in [
        ...declared.allMatches(text),
        ...opened.allMatches(text),
      ]) {
        names.add(m.group(1)!);
      }
    }
    return names;
  }

  test('every box name in the code is a safe package entry name', () {
    final names = collect();
    // Tarama gerçekten kutu buldu (regex bozulursa sessizce 0 geçmesin).
    expect(names.length, greaterThan(40));
    expect(names, containsAll(['lifeos', 'lifeos_events', 'app_meta']));
    for (final name in names) {
      // Hive dosya adı: ad küçük harfe çevrilip ".hive" eklenir; hazırlık
      // kutusu (encrypted_box_opener) "<ad>__enc" kullanır.
      for (final file in [
        '${name.toLowerCase()}.hive',
        '${name.toLowerCase()}__enc.hive',
      ]) {
        expect(
          TransferFormat.isSafeName(file),
          isTrue,
          reason: 'box "$name" -> "$file" would make export refuse',
        );
      }
    }
  });

  test('box count leaves a wide margin under the package entry limit', () {
    // Veri tabanları + keys.json için 8 pay; kutu sayısı 2 katına çıksa da sığar.
    expect(collect().length * 2 + 8, lessThan(TransferFormat.maxEntries));
  });
}
