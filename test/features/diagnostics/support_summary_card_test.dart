import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/support_summary_provider.dart';
import 'package:lifeos/core/diagnostics/support_summary.dart';
import 'package:lifeos/features/diagnostics/support_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _marker = 'SYNTHETIC_PRIVATE_JOURNAL_TOKEN_EMAIL_2f8a';

class _Source implements SupportSummaryMetadataSource {
  _Source({this.fail = false});
  final bool fail;
  @override
  SupportSummaryFields read() {
    if (fail) throw StateError(_marker);
    return SupportSummaryFields.fromMetadata(
      appMeta: {
        'appVersion': '1.6.1',
        'buildNumber': 27,
        'schemaVersion': 9,
        'journal': _marker,
      },
      scopedMeta: {
        'syncEnabled': true,
        'syncStatus': 'error',
        'lastSyncError': _marker,
      },
    );
  }
}

Future<void> _mount(
  WidgetTester tester, {
  required SupportSummaryMetadataSource source,
  required SupportSummaryClipboardWriter copy,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supportSummaryMetadataSourceProvider.overrideWithValue(source),
        supportSummaryClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 10, 20),
        ),
        supportSummaryOsFamilyProvider.overrideWithValue(SupportOsFamily.ios),
        supportSummaryClipboardWriterProvider.overrideWithValue(copy),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: SingleChildScrollView(child: SupportSummaryCard()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('real card/controller only copy after the explicit copy tap', (
    tester,
  ) async {
    final copied = <String>[];
    await _mount(
      tester,
      source: _Source(),
      copy: (text) async {
        copied.add(text);
      },
    );
    expect(copied, isEmpty);
    expect(find.byKey(const ValueKey('support-summary-preview')), findsNothing);
    expect(find.byKey(const ValueKey('support-summary-copy')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('support-summary-generate')));
    await tester.pumpAndSettle();
    expect(copied, isEmpty);
    final preview = tester
        .widget<SelectableText>(
          find.byKey(const ValueKey('support-summary-preview')),
        )
        .data!;
    expect(preview, isNot(contains(_marker)));
    final copyButton = find.byKey(const ValueKey('support-summary-copy'));
    await tester.ensureVisible(copyButton);
    await tester.tap(copyButton);
    await tester.pumpAndSettle();
    expect(copied, [preview]);
    expect(find.text('Summary copied'), findsOneWidget);
  });

  testWidgets(
    'clipboard exception shows a fixed message, no sensitive marker',
    (tester) async {
      await _mount(
        tester,
        source: _Source(),
        copy: (_) async {
          throw StateError(_marker);
        },
      );
      await tester.tap(find.byKey(const ValueKey('support-summary-generate')));
      await tester.pumpAndSettle();
      final copyButton = find.byKey(const ValueKey('support-summary-copy'));
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't copy the summary. Try again."),
        findsOneWidget,
      );
      expect(find.textContaining(_marker), findsNothing);
    },
  );

  testWidgets('metadata exception offers no copy and exposes no raw error', (
    tester,
  ) async {
    final copied = <String>[];
    await _mount(
      tester,
      source: _Source(fail: true),
      copy: (text) async {
        copied.add(text);
      },
    );
    await tester.tap(find.byKey(const ValueKey('support-summary-generate')));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't create the summary. Try again."),
      findsOneWidget,
    );
    expect(find.textContaining(_marker), findsNothing);
    expect(find.byKey(const ValueKey('support-summary-copy')), findsNothing);
    expect(copied, isEmpty);
  });
}
