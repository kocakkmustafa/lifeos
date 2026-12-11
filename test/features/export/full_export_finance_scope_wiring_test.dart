// Kaynak testi: üretim dışa aktarım yolu finans sahibi süzgecini verir. Süzgeç
// verilmezse finans türleri boş çıkar (güvenli ama işlevsiz), bu yüzden bağ
// kopmamalıdır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('üretim yolu FinanceExportOwnerScope.capture süzgecini verir', () {
    final text = File(
      'lib/features/export/full_export_actions.dart',
    ).readAsStringSync();
    expect(text, contains('FullExportService('));
    expect(text, contains('financeScope: FinanceExportOwnerScope.capture'));
  });

  test('lib içindeki her FullExportService oluşturucusu süzgeç verir', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('core/export/full_export_service.dart')) continue;
      final t = f.readAsStringSync();
      if (t.contains('FullExportService(')) {
        expect(t, contains('financeScope:'), reason: f.path);
      }
    }
  });
}
