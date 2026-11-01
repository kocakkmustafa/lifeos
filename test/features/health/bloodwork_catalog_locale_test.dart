import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_entry_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/features/templates/universal_template_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/app_theme.dart';

Widget _app(Widget page, String locale, Brightness brightness) => ProviderScope(
  overrides: [
    bloodworkEntriesProvider.overrideWith(
      (ref) async => [
        {'markerId': 'hct', 'value': 42.0, 'date': '2026-07-01T12:00:00.000'},
      ],
    ),
  ],
  child: MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildAppTheme(brightness: brightness),
    home: page,
  ),
);

void main() {
  test('copy keys exactly cover 49 markers and 7 panels without extra IDs', () {
    expect(kBloodMarkers.length, 49);
    expect(kBloodPanels.length, 7);
    expect(
      bloodMarkerCopy.keys.toSet(),
      kBloodMarkers.map((m) => m.id).toSet(),
    );
    expect(bloodPanelCopy.keys.toSet(), kBloodPanels.map((p) => p.id).toSet());
    for (final copy in bloodMarkerCopy.values) {
      for (final text in [copy.name, copy.description]) {
        expect(text.en.trim(), isNotEmpty);
        expect(text.tr.trim(), isNotEmpty);
        expect(RegExp('[çğıöşüÇĞİÖŞÜ]').hasMatch(text.en), isFalse);
      }
    }
    for (final copy in bloodPanelCopy.values) {
      for (final text in [copy.name, copy.topic, copy.description]) {
        expect(text.en.trim(), isNotEmpty);
        expect(text.tr.trim(), isNotEmpty);
        expect(RegExp('[çğıöşüÇĞİÖŞÜ]').hasMatch(text.en), isFalse);
      }
    }
  });

  test(
    'regional Turkish and English fallback resolve copy without mutating data',
    () {
      final marker = findMarker('ft4')!;
      expect(marker.nameOf(AppLocalizationsTr('tr_TR')), 'Serbest T4');
      expect(marker.nameOf(AppLocalizationsTr('tr-TR')), 'Serbest T4');
      // fr is a supported catalog locale since the 14-language catalog; the
      // English fallback is exercised with a tag outside the product set.
      expect(marker.nameOf(AppLocalizationsEn('sv')), 'Free T4');
      expect(identical(marker, findMarker('ft4')), isTrue);
      for (final m in kBloodMarkers) {
        expect(m.statusFor(m.refLow - 1), BloodMarkerStatus.low);
        expect(m.statusFor(m.refHigh + 1), BloodMarkerStatus.high);
        expect(m.normalize(m.refLow), 0);
        expect(m.normalize(m.refHigh), 1);
      }
    },
  );

  test('unknown custom catalog objects preserve their own text', () {
    const marker = BloodMarker(
      id: 'custom',
      name: 'Own label',
      shortName: 'OWN',
      unit: 'own',
      refLow: 1,
      refHigh: 2,
      category: BloodMarkerCategory.hematology,
      description: 'Own description',
      lowImpact: 'own low',
      highImpact: 'own high',
    );
    const panel = BloodPanel(
      id: 'custom',
      name: 'Own panel',
      tagline: 'Own tagline',
      description: 'Own panel description',
      markerIds: ['custom'],
      icon: Icons.science,
      accent: Colors.blue,
    );
    for (final l10n in [AppLocalizationsEn(), AppLocalizationsTr()]) {
      expect(marker.nameOf(l10n), marker.name);
      expect(marker.descriptionOf(l10n), marker.description);
      expect(panel.nameOf(l10n), panel.name);
      expect(panel.descriptionOf(l10n), panel.description);
      expect(panel.taglineOf(l10n), panel.tagline);
    }
  });

  for (final locale in ['en', 'tr']) {
    final tr = locale == 'tr';
    final hct = tr ? 'Hematokrit' : 'Hematocrit';
    final wbc = tr ? 'Lökosit' : 'White blood cells';
    final panel = tr ? 'Tam Kan Sayımı (CBC)' : 'Complete blood count (CBC)';
    for (final brightness in Brightness.values) {
      final label = '$locale ${brightness.name}';
      Future<void> mount(WidgetTester tester, Widget page) async {
        tester.view.physicalSize = const Size(900, 1900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(_app(page, locale, brightness));
        await tester.pump();
      }

      testWidgets('$label persisted list uses localized marker and date', (
        tester,
      ) async {
        await mount(tester, const BloodworkScreen());
        expect(find.text(hct), findsOneWidget);
        expect(
          find.textContaining(tr ? '1 Tem 2026' : 'Jul 1, 2026'),
          findsOneWidget,
        );
        expect(find.text('42 %'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$label detail uses factual copy, not diagnostic impact text', (
        tester,
      ) async {
        await mount(tester, const MarkerDetailScreen(markerId: 'hct'));
        expect(find.text(hct), findsOneWidget);
        expect(
          find.text(
            tr
                ? 'Kandaki kırmızı hücrelerin hacim oranı.'
                : 'The proportion of blood volume occupied by red blood cells.',
          ),
          findsOneWidget,
        );
        await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
        await tester.pump();
        expect(
          find.text(tr ? 'Bu aralıklar hakkında' : 'About these ranges'),
          findsOneWidget,
        );
        expect(
          find.text(tr ? 'Sonuçlarını değerlendir' : 'Review your results'),
          findsOneWidget,
        );
        expect(find.text(findMarker('hct')!.lowImpact), findsNothing);
        expect(find.text(findMarker('hct')!.highImpact), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$label picker searches displayed name and short code', (
        tester,
      ) async {
        await mount(tester, const BloodworkEntryScreen(markerId: 'hct'));
        expect(find.text(hct), findsOneWidget);
        await tester.tap(find.text(hct));
        await tester.pumpAndSettle();
        final search = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.prefixIcon is Icon,
        );
        expect(search, findsOneWidget);
        await tester.enterText(search, tr ? 'lökosit' : 'white blood');
        await tester.pump();
        expect(find.text(wbc), findsOneWidget);
        await tester.enterText(search, tr ? 'İNSÜLİN' : 'INSULIN');
        await tester.pump();
        expect(
          find.text(tr ? 'Açlık İnsülini' : 'Fasting insulin'),
          findsOneWidget,
        );
        await tester.enterText(search, '  WBC  ');
        await tester.pump();
        expect(find.text(wbc), findsOneWidget);
        await tester.tap(find.text(wbc));
        await tester.pumpAndSettle();
        expect(find.text(wbc), findsOneWidget);
        expect(find.text(hct), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$label library searches localized panel copy', (
        tester,
      ) async {
        await mount(tester, const UniversalTemplateScreen());
        expect(find.text(panel), findsOneWidget);
        await tester.enterText(
          find.byType(TextField),
          tr ? 'hematoloji' : 'hematology',
        );
        await tester.pump();
        expect(find.text(panel), findsOneWidget);
        expect(
          find.text(tr ? '6 belirteç · hematoloji' : '6 markers · hematology'),
          findsOneWidget,
        );
        await tester.enterText(find.byType(TextField), 'no-such-panel');
        await tester.pump();
        expect(find.text(panel), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$label all marker detail bodies resolve by stable ID', (
        tester,
      ) async {
        for (final marker in kBloodMarkers) {
          await mount(
            tester,
            MarkerDetailScreen(key: ValueKey(marker.id), markerId: marker.id),
          );
          final l10n = lookupAppLocalizations(Locale(locale));
          final copy = bloodMarkerCopy[marker.id]!;
          expect(find.text(tr ? copy.name.tr : copy.name.en), findsWidgets);
          expect(
            find.text(tr ? copy.description.tr : copy.description.en),
            findsOneWidget,
          );
          expect(
            find.text(l10n.bloodCatalogRangeBody, skipOffstage: false),
            findsOneWidget,
          );
          expect(
            find.text(marker.lowImpact, skipOffstage: false),
            findsNothing,
          );
          expect(
            find.text(marker.highImpact, skipOffstage: false),
            findsNothing,
          );
          expect(tester.takeException(), isNull, reason: marker.id);
        }
      });

      testWidgets('$label all panel names search to the matching card', (
        tester,
      ) async {
        await mount(tester, const UniversalTemplateScreen());
        final l10n = lookupAppLocalizations(Locale(locale));
        for (final panel in kBloodPanels) {
          await tester.enterText(find.byType(TextField), panel.nameOf(l10n));
          await tester.pump();
          expect(
            find.byWidgetPredicate(
              (w) => w is Text && w.data == panel.nameOf(l10n),
            ),
            findsOneWidget,
          );
          await tester.enterText(
            find.byType(TextField),
            panel.nameOf(l10n).toUpperCase(),
          );
          await tester.pump();
          expect(
            find.byWidgetPredicate(
              (w) => w is Text && w.data == panel.nameOf(l10n),
            ),
            findsOneWidget,
          );
          expect(find.text(panel.taglineOf(l10n)), findsOneWidget);
          expect(
            panel.taglineOf(l10n),
            startsWith(l10n.templatesMetaMarkerCount(panel.markerIds.length)),
          );
          expect(
            panel.descriptionOf(l10n),
            tr
                ? bloodPanelCopy[panel.id]!.description.tr
                : bloodPanelCopy[panel.id]!.description.en,
          );
          expect(tester.takeException(), isNull, reason: panel.id);
        }
      });
    }
  }
}
