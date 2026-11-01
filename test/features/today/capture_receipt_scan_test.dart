// FK6 — kayıt çubuğunda "Fiş tara": ilk dokunuşta açıklama, sonra onay kartı.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/receipt_scan_service.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Source implements ReceiptImageSource {
  int captures = 0;
  @override
  Future<String?> capture() async {
    captures++;
    return '/tmp/does-not-matter.jpg';
  }
}

class _Reader implements ReceiptTextReader {
  _Reader(this.lines);
  final List<String> lines;
  @override
  Future<List<String>?> readLines(String imagePath) async => lines;
}

Widget _harness(_Source source, List<String> lines) => ProviderScope(
  overrides: [
    receiptScanServiceProvider.overrideWith(
      (ref) => ReceiptScanService(source, _Reader(lines), remove: (_) async {}),
    ),
    currencyCodeProvider.overrideWith((ref) async => 'TRY'),
    currencySymbolProvider.overrideWith((ref) async => '₺'),
    todayDateProvider.overrideWith((ref) => DateTime(2026, 11, 1)),
  ],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: CaptureBar()),
  ),
);

final _button = find.byKey(const ValueKey('capture-receipt-scan'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ilk dokunuş: açıklama; Vazgeç → kamera açılmaz', (tester) async {
    final source = _Source();
    await tester.pumpWidget(_harness(source, const []));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('Fişi tara'), findsOneWidget);
    expect(find.textContaining('görüntü saklanmaz'), findsOneWidget);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(source.captures, 0);
    // Vazgeçilen açıklama bir dahaki dokunuşta yine gösterilir.
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('Fişi tara'), findsOneWidget);
  });

  testWidgets('Devam → tarama → onay kartı: tutar, satıcı, tarih notu', (
    tester,
  ) async {
    final source = _Source();
    await tester.pumpWidget(
      _harness(source, ['MİGROS', 'TARİH: 28.10.2026', 'TOPLAM *245,90 TL']),
    );
    await tester.tap(_button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();

    expect(source.captures, 1);
    expect(find.byType(CaptureConfirmSheet), findsOneWidget);
    expect(find.textContaining('MİGROS'), findsWidgets);
    expect(find.textContaining('245.9'), findsWidgets);
    expect(find.textContaining('Fiş tarihi:'), findsOneWidget);
    expect(find.textContaining('saklanmadı'), findsOneWidget);

    // Onaysız hiçbir şey yazılmaz: iptal kartı kapatır.
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(CaptureConfirmSheet), findsNothing);

    // Açıklama yalnız ilk kez: ikinci dokunuş doğrudan kameraya gider.
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.text('Fişi tara'), findsNothing);
    expect(source.captures, 2);
  });

  testWidgets('toplam yoksa nazik bilgi, kart açılmaz', (tester) async {
    SharedPreferences.setMockInitialValues({
      kReceiptScanRationaleSeenKey: true,
    });
    await tester.pumpWidget(_harness(_Source(), ['Merhaba']));
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.textContaining('toplam bulunamadı'), findsOneWidget);
    expect(find.byType(CaptureConfirmSheet), findsNothing);
  });
}
