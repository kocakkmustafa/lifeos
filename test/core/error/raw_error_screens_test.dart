import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/ai_gateway_failure.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/features/health_logs/health_logs_screen.dart';
import 'package:lifeos/features/health_logs/presentation/health_logs_provider.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

const _raw = 'RAW_BOOM_7731_internal_path';

class _ThrowingLogs extends HealthLogsNotifier {
  @override
  Future<HealthLogsState> build() async => throw StateError(_raw);
}

class _ThrowingBackup extends BackupRestoreController {
  @override
  BackupRestoreState build() => throw StateError(_raw);
}

Widget _app(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

void _expectMappedNoRaw(WidgetTester tester) {
  expect(find.textContaining(_raw), findsNothing);
  expect(find.textContaining(_en.appFailureUnknownWhat), findsOneWidget);
}

Future<void> _openDetails(WidgetTester tester) async {
  await tester.tap(find.text(_en.appFailureDetailsLabel));
  await tester.pump();
  expect(find.textContaining(_raw), findsOneWidget);
}

void main() {
  testWidgets('FailureDetailBlock: mapped text, raw only after "Details"', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(FailureDetailBlock(failure: appFailureFrom(StateError(_raw)))),
    );
    _expectMappedNoRaw(tester);
    await _openDetails(tester);
    expect(find.byType(SelectableText), findsOneWidget);
  });

  testWidgets('failureSnackBar: mapped text; raw in copyable dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              failureSnackBar(context, appFailureFrom(StateError(_raw))),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _expectMappedNoRaw(tester);
    await tester.tap(find.text(_en.appFailureDetailsLabel));
    await tester.pumpAndSettle();
    expect(find.textContaining(_raw), findsOneWidget);
  });

  testWidgets('HealthLogsScreen error: no raw text, details has it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const HealthLogsScreen(),
        overrides: [healthLogsProvider.overrideWith(_ThrowingLogs.new)],
      ),
    );
    await tester.pumpAndSettle();
    _expectMappedNoRaw(tester);
    await _openDetails(tester);
  });

  testWidgets('BackupRestoreScreen error: no raw text, details has it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const BackupRestoreScreen(),
        overrides: [
          backupRestoreControllerProvider.overrideWith(_ThrowingBackup.new),
        ],
      ),
    );
    await tester.pumpAndSettle();
    _expectMappedNoRaw(tester);
    await _openDetails(tester);
  });

  testWidgets('SearchScreen error: no raw text, details has it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SearchScreen(),
        overrides: [
          searchDataProvider.overrideWith(
            (ref) async => throw StateError(_raw),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    _expectMappedNoRaw(tester);
    await _openDetails(tester);
  });

  test(
    'appFailureFrom: transport -> network, other -> unknown, cause kept',
    () {
      expect(
        appFailureFrom(const SocketException(_raw)),
        isA<NetworkUnavailableFailure>(),
      );
      final f = appFailureFrom(StateError(_raw));
      expect(f, isA<UnknownFailure>());
      expect(f.detail, contains(_raw));
      expect(f.toString(), isNot(contains(_raw)));
    },
  );

  group('LIFE-177b residue: disabled / non-transport unavailable', () {
    for (final lang in ['tr', 'en']) {
      for (final code in ['disabled', 'unavailable']) {
        test('$code keeps "text kept" copy, not restart copy ($lang)', () {
          final loc = lookupAppLocalizations(Locale(lang));
          final e = AiGatewayException(code);
          expect(e.toAppFailure(), isNull);
          final text = aiGatewayFailureText(loc, e);
          expect(text, loc.aiGatewayUnavailable);
          expect(
            text,
            isNot(contains(loc.appFailureUnknownAction)),
            reason: 'must not be the restart message',
          );
          // "Metniniz korundu" / "Your text has been kept"
          expect(
            text,
            contains(lang == 'tr' ? 'Metniniz korundu' : 'text has been kept'),
          );
        });
      }
    }
  });
}
