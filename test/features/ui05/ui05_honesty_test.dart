// LIFE-UI-05: dürüstlük — sohbet yalnız gider/gelir (finance_tx) yazar; Finans
// ve Varlık ekranlarında "Sohbette ekle" yalnız bu işlem listelerinde geçer,
// diğer her yerde "Sohbette sor". Sohbet yazınca finans ekranları tazelenir.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String p) => File(p).readAsStringSync();

void main() {
  const writeGuards = [
    'lib/features/chat/chat_page.dart',
    'lib/features/today/presentation/screens/ai_journal_entry_screen.dart',
  ];
  for (final f in writeGuards) {
    for (final p in [
      'todayTransactionsProvider',
      'budgetsProvider',
      'weeklyReflectionProvider',
      'monthlyIncomeProvider',
      'financeMonthSummaryProvider',
      'financeMonthTransactionsProvider',
    ]) {
      test('$f yazım sonrası $p invalidate eder', () {
        expect(_read(f), contains('container.invalidate($p)'));
      });
    }
  }

  // "chatAdd" yalnız gider/gelir işlem listelerini gösteren ekranlarda.
  const addAllowed = {
    'lib/features/finance/finance_screen.dart',
    'lib/features/finance/finance_transactions_screen.dart',
    'lib/features/finance/screens/finance_quick_entry_screen.dart',
  };
  final files = [
    ...Directory('lib/features/finance').listSync(recursive: true),
    ...Directory('lib/features/assets').listSync(recursive: true),
    ...Directory('lib/features/categories').listSync(recursive: true),
    ...Directory('lib/features/trackers').listSync(recursive: true),
    ...Directory('lib/features/search').listSync(recursive: true),
    ...Directory('lib/features/lifecenter').listSync(recursive: true),
  ].whereType<File>().where((f) => f.path.endsWith('.dart'));
  test('chatAdd/chatFix/chatReply yalnız izinli finans ekranlarında', () {
    final bad = <String>[];
    for (final f in files) {
      final src = f.readAsStringSync();
      final usesWrite = RegExp(
        r'\.(chatAdd|chatFix|chatReply)\b',
      ).hasMatch(src);
      if (usesWrite && !addAllowed.contains(f.path)) bad.add(f.path);
    }
    expect(bad, isEmpty);
  });
}
