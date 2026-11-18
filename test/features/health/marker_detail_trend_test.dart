// LOOP 7 WP1 (L7.1) — MarkerDetailScreen trend + "doktora danış" katmanı.
//
// Trend/consult section reads the same real source of truth as
// /health/bloodwork (bloodworkEntriesProvider). These tests lock: <2 points
// -> honest "not enough data" text (never a fabricated curve); >=2 points ->
// a real chart; consult card only renders when consultFlag != none; and the
// consult copy is KESİNLİKLE non-diagnostic (no disease/diagnosis wording).
//
// Note: the consult/impact cards sit below the fold in the default test
// viewport, so assertions on them use `skipOffstage: false` — they still
// exist in the tree (a real ListView renders all its children eagerly), just
// not painted on the visible surface.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart'
    show bloodworkEntriesProvider;
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

// 'glucose' — refLow: 70, refHigh: 99 (mg/dL). Span 29 → severe threshold is
// a delta of >= 14.5 beyond the reference bound.
const _markerId = 'glucose';

Map<String, dynamic> _row(double value, DateTime date) => {
  'markerId': _markerId,
  'value': value,
  'date': date.toIso8601String(),
};

Widget _harness(
  List<Map<String, dynamic>> rows, {
  Locale locale = const Locale('tr'),
}) {
  return ProviderScope(
    overrides: [bloodworkEntriesProvider.overrideWith((ref) async => rows)],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MarkerDetailScreen(markerId: _markerId),
    ),
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(MarkerDetailScreen)))!;

void main() {
  testWidgets('0 kayıt -> trend bölümü tamamen gizli (fabricated değil)', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const []));
    await tester.pump();
    final l10n = _l10n(tester);

    expect(find.text(l10n.bloodTrendTitle, skipOffstage: false), findsNothing);
    expect(find.byType(LifeColumnChart, skipOffstage: false), findsNothing);
  });

  testWidgets('1 kayıt -> dürüst "yetersiz veri" metni, gerçek grafik YOK', (
    tester,
  ) async {
    await tester.pumpWidget(_harness([_row(85, DateTime(2026, 6, 1))]));
    await tester.pump();
    final l10n = _l10n(tester);

    expect(
      find.text(l10n.bloodTrendTitle, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text(l10n.bloodTrendSingle, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(LifeColumnChart, skipOffstage: false), findsNothing);
  });

  testWidgets(
    '>=2 kayıt (sağlıklı) -> gerçek grafik render edilir, consult kartı YOK',
    (tester) async {
      await tester.pumpWidget(
        _harness([
          _row(85, DateTime(2026, 5, 1)),
          _row(88, DateTime(2026, 6, 1)),
        ]),
      );
      await tester.pump();
      final l10n = _l10n(tester);

      expect(
        find.text(l10n.bloodTrendTitle, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(LifeColumnChart, skipOffstage: false), findsOneWidget);
      expect(
        find.text(l10n.bloodConsultPersistent, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text(l10n.bloodConsultSevere, skipOffstage: false),
        findsNothing,
      );
    },
  );

  testWidgets(
    'son iki test aynı yönde referans dışı -> persistentOutOfRange kartı + disclaimer',
    (tester) async {
      await tester.pumpWidget(
        _harness([
          _row(
            105,
            DateTime(2026, 5, 1),
          ), // > refHigh 99, distance 6 (not severe)
          _row(
            110,
            DateTime(2026, 6, 1),
          ), // > refHigh 99, distance 11 (not severe)
        ]),
      );
      await tester.pump();
      final l10n = _l10n(tester);

      expect(
        find.text(l10n.bloodConsultPersistent, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text(l10n.bloodConsultSevere, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text(l10n.bloodConsultDisclaimer, skipOffstage: false),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'tek testte ciddi referans-dışı değer -> severeOutOfRange kartı',
    (tester) async {
      // distance = 130 - 99 = 31 >= span(29)*0.5=14.5 -> severe, even as a
      // single reading.
      await tester.pumpWidget(_harness([_row(130, DateTime(2026, 6, 1))]));
      await tester.pump();
      final l10n = _l10n(tester);

      expect(
        find.text(l10n.bloodConsultSevere, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text(l10n.bloodConsultPersistent, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text(l10n.bloodConsultDisclaimer, skipOffstage: false),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'yüksek -> normale döndü (zıt/karışık örüntü) -> consult kartı YOK',
    (tester) async {
      await tester.pumpWidget(
        _harness([
          _row(108, DateTime(2026, 5, 1)),
          _row(90, DateTime(2026, 6, 1)),
        ]),
      );
      await tester.pump();
      final l10n = _l10n(tester);

      expect(
        find.text(l10n.bloodConsultPersistent, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.text(l10n.bloodConsultSevere, skipOffstage: false),
        findsNothing,
      );
    },
  );

  testWidgets(
    'dürüstlük sözleşmesi: consult öneri metinleri (TR+EN) tanı/hastalık dili içermez',
    (tester) async {
      for (final locale in [const Locale('tr'), const Locale('en')]) {
        await tester.pumpWidget(_harness(const [], locale: locale));
        await tester.pump();
        final l10n = _l10n(tester);

        const forbidden = ['tanı', 'diagnos', 'hastalık', 'disease'];
        for (final word in forbidden) {
          expect(
            l10n.bloodConsultPersistent.toLowerCase().contains(word),
            isFalse,
            reason:
                '[$locale] bloodConsultPersistent "$word" içeriyor — non-diagnostic olmalı',
          );
          expect(
            l10n.bloodConsultSevere.toLowerCase().contains(word),
            isFalse,
            reason:
                '[$locale] bloodConsultSevere "$word" içeriyor — non-diagnostic olmalı',
          );
        }
      }
    },
  );
}
