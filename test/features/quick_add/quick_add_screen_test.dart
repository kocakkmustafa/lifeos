// v2 perf-P0: quick_add_screen.dart `_row()` içindeki TextField satır içinde
// yeni `TextEditingController(...)` yaratıyordu (referans saklanmıyor, hiç
// dispose edilmiyordu) → her tuş vuruşunda (onChanged → provider state →
// tüm ekran rebuild) sızan controller + imleç zıplaması. Bu test, iki ayrı
// yazım sonrasında TextField'ın controller ÖRNEĞİNİN aynı kaldığını
// (identical()) doğrular — regresyon durumunda her rebuild'de yeni bir
// controller yaratılır ve bu test kırmızı olur.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final tracker = const Tracker(
    id: 'tracker-1',
    title: 'Su',
    icon: 'water_drop',
    colorHex: '#2196F3',
    sortOrder: 0,
    isArchived: false,
    pinnedRank: 0,
    valueType: TrackerValueType.numeric,
    unit: 'ml',
    createdAtEpochMs: 0,
    updatedAtEpochMs: 0,
  );

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pinnedTrackersProvider.overrideWithValue([tracker]),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuickAddScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'iki ardışık yazım arasında satır TextField controller örneği AYNI kalır',
    (tester) async {
      await pumpScreen(tester);

      final valueField = find.byType(TextField).first;

      final firstController = tester.widget<TextField>(valueField).controller;
      expect(firstController, isNotNull);

      await tester.enterText(valueField, '1');
      await tester.pumpAndSettle();

      final secondController = tester.widget<TextField>(valueField).controller;
      expect(
        identical(firstController, secondController),
        isTrue,
        reason:
            'onChanged sonrası provider state değişip ekran rebuild '
            'olduğunda aynı satır için controller AYNI örnek kalmalı; '
            'aksi halde her karakterde sızan bir controller yaratılıyor '
            'demektir.',
      );

      await tester.enterText(valueField, '12');
      await tester.pumpAndSettle();

      final thirdController = tester.widget<TextField>(valueField).controller;
      expect(identical(firstController, thirdController), isTrue);
    },
  );
}
