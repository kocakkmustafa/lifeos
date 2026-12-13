import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Widget _harness(Override override) => ProviderScope(
  overrides: [override],
  child: const MaterialApp(
    locale: Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: CycleSection(),
      ),
    ),
  ),
);

void main() {
  testWidgets('opt-in yok + kapı kapalı → modül tamamen gizli', (tester) async {
    await tester.pumpWidget(
      _harness(cycleProfileProvider.overrideWith((ref) async => null)),
    );
    await tester.pump();
    expect(find.byType(CycleOptInCard), findsNothing);
    expect(find.byType(CycleStatusCard), findsNothing);
    expect(find.byType(CycleSetupForm), findsNothing);
  });

  testWidgets('profil var → faz durum kartı görünür', (tester) async {
    await tester.pumpWidget(
      _harness(
        cycleProfileProvider.overrideWith(
          (ref) async => CycleProfile(
            cycleLength: 28,
            lastPeriodStart: DateTime.now().subtract(const Duration(days: 2)),
            regularity: 'düzenli',
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CycleStatusCard), findsOneWidget);
  });

  testWidgets('faz başlığı + faz şeridi locale\'e göre localize edilir (tr)', (
    tester,
  ) async {
    // lastPeriodStart 2 gün önce → dayInCycle=2 → menstrual faz.
    await tester.pumpWidget(
      _harness(
        cycleProfileProvider.overrideWith(
          (ref) async => CycleProfile(
            cycleLength: 28,
            lastPeriodStart: DateTime.now().subtract(const Duration(days: 2)),
            regularity: 'düzenli',
          ),
        ),
      ),
    );
    await tester.pump();

    // 'Adet' hem h1 faz başlığında hem faz şeridi etiketinde görünür — ikisi
    // de artık CyclePhase enum kimliğinden l10n ile üretiliyor (P1-2 fix);
    // string-eşleşmeli eski koddaki gibi sessizce bozulmadığını doğrular.
    expect(find.text('Adet'), findsNWidgets(2));
    // Diğer üç faz şeridi etiketi de TR l10n'dan (hardcoded değil).
    expect(find.text('Foliküler'), findsOneWidget);
    expect(find.text('Ovülasyon'), findsOneWidget);
    expect(find.text('Luteal'), findsOneWidget);
  });
}
