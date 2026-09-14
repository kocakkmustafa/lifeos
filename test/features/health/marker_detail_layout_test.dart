import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

void main() {
  for (final locale in ['tr', 'en']) {
    for (final brightness in Brightness.values) {
      for (final width in [360.0, 393.0]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('$locale ${brightness.name} width$width scale$scale '
              'all marker reference labels fit without shrinking text', (
            tester,
          ) async {
            tester.view.physicalSize = Size(width, 820);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            for (final marker in kBloodMarkers) {
              await tester.pumpWidget(
                ProviderScope(
                  key: ValueKey(marker.id),
                  overrides: [
                    bloodworkEntriesProvider.overrideWith(
                      (ref) async => <Map<String, dynamic>>[],
                    ),
                  ],
                  child: MaterialApp(
                    locale: Locale(locale),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    theme: buildAppTheme(brightness: brightness),
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(scale)),
                      child: child!,
                    ),
                    home: MarkerDetailScreen(markerId: marker.id),
                  ),
                ),
              );
              await tester.pump();
              expect(tester.takeException(), isNull, reason: marker.id);
              final l10n = AppLocalizations.of(
                tester.element(find.byType(MarkerDetailScreen)),
              )!;
              await tester.scrollUntilVisible(
                find.text(l10n.healthReferenceRange),
                180,
                scrollable: find.byType(Scrollable).first,
              );
              final labels = [
                l10n.healthStatusLow,
                l10n.healthStatusOptimal,
                l10n.healthStatusBorderlineLong,
                l10n.healthStatusHigh,
                '${marker.refLow.toStringAsFixed(marker.refLow < 10 ? 2 : 0)} '
                    '${marker.unit}',
                '${marker.refHigh.toStringAsFixed(marker.refHigh < 10 ? 2 : 0)} '
                    '${marker.unit}',
              ];
              for (final label in labels) {
                final text = find.text(label).first;
                await tester.ensureVisible(text);
                await tester.pump();
                expect(tester.takeException(), isNull, reason: marker.id);
                final card = find
                    .ancestor(of: text, matching: find.byType(GlassCard))
                    .first;
                final cardRect = tester.getRect(card);
                final textRect = tester.getRect(text);
                expect(
                  textRect.left,
                  greaterThanOrEqualTo(cardRect.left),
                  reason: '${marker.id} $label left edge',
                );
                expect(
                  textRect.right,
                  lessThanOrEqualTo(cardRect.right),
                  reason: '${marker.id} $label right edge',
                );
                expect(text.hitTestable(), findsOneWidget);
                expect(
                  MediaQuery.textScalerOf(tester.element(text)).scale(11),
                  11 * scale,
                );
              }
              final lowText = find.text(labels[4]).first;
              final highText = find.text(labels[5]).first;
              final rangeCard = find
                  .ancestor(of: lowText, matching: find.byType(GlassCard))
                  .first;
              final cardRect = tester.getRect(rangeCard);
              final lowRect = tester.getRect(lowText);
              final highRect = tester.getRect(highText);
              // Existing card padding18 + border1 stays unchanged.
              final contentWidth = cardRect.width - 38;
              if (lowRect.width + highRect.width + 12 <= contentWidth) {
                expect(lowRect.top, highRect.top, reason: marker.id);
                expect(
                  lowRect.left,
                  closeTo(cardRect.left + 19, 0.01),
                  reason: '${marker.id} low stays at the leading edge',
                );
                expect(
                  highRect.right,
                  closeTo(cardRect.right - 19, 0.01),
                  reason: '${marker.id} high stays at the trailing edge',
                );
              }
            }
          });
        }
      }
    }
  }
}
