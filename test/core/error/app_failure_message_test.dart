import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _raw = 'RAW_CAUSE_SECRET_9137 SocketException: host lookup';

List<AppFailure> _allKinds() => const [
  NetworkUnavailableFailure(cause: _raw),
  SessionFailure(cause: _raw),
  RateLimitedFailure(cause: _raw),
  ConflictFailure(cause: _raw),
  OutcomeUnknownFailure(cause: _raw),
  StorageFailure(cause: _raw),
  ValidationFailure(cause: _raw),
  UnknownFailure(cause: _raw),
];

void main() {
  group('appFailureMessage', () {
    for (final code in ['tr', 'en']) {
      test('every subtype has three filled parts and no raw cause ($code)', () {
        final loc = lookupAppLocalizations(Locale(code));
        for (final failure in _allKinds()) {
          final m = appFailureMessage(loc, failure);
          for (final part in [m.what, m.safe, m.action]) {
            expect(part.trim(), isNotEmpty, reason: '${failure.runtimeType}');
            expect(part, isNot(contains('RAW_CAUSE')));
            expect(part, isNot(contains('SocketException')));
          }
          expect(m.toString(), isNot(contains('RAW_CAUSE')));
          expect(failure.toString(), isNot(contains('RAW_CAUSE')));
          expect(failure.detail, _raw);
        }
      });
    }

    test('the eight subtypes map to eight distinct messages', () {
      final loc = lookupAppLocalizations(const Locale('en'));
      final whats = _allKinds().map((f) => appFailureMessage(loc, f).what);
      expect(whats.toSet().length, 8);
    });

    test('unknown outcome never offers a retry', () {
      for (final code in ['tr', 'en']) {
        final loc = lookupAppLocalizations(Locale(code));
        const failure = OutcomeUnknownFailure(cause: _raw);
        expect(failure.safeToRetry, isFalse);
        expect(appFailureMessage(loc, failure).canRetry, isFalse);
      }
      final en = lookupAppLocalizations(const Locale('en'));
      expect(
        appFailureMessage(en, const OutcomeUnknownFailure()).safe,
        contains('still on this device'),
      );
      // No unproven reassurance: unknown cause and conflicts never claim
      // "your data is safe" / "nothing was overwritten".
      expect(
        appFailureMessage(en, const UnknownFailure()).safe,
        'Nothing was deleted; your last change may not have been saved.',
      );
      expect(
        appFailureMessage(en, const ConflictFailure()).safe,
        isNot(contains('overwritten')),
      );
      final tr = lookupAppLocalizations(const Locale('tr'));
      expect(
        appFailureMessage(tr, const UnknownFailure()).safe,
        'Bir şey silinmedi; son değişikliğin kaydedilmemiş olabilir.',
      );
      expect(
        appFailureMessage(tr, const ConflictFailure()).safe,
        'İki sürüm çakıştı; cihazındaki sürüm duruyor.',
      );
      expect(
        appFailureMessage(en, const NetworkUnavailableFailure()).canRetry,
        isTrue,
      );
    });
  });

  test('appFailure key set is identical in all arb files', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => RegExp(r'app_[A-Za-z_0-9]+\.arb$').hasMatch(f.path))
        .toList();
    expect(files.length, greaterThanOrEqualTo(14));
    Set<String> keysOf(File f) =>
        (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>).keys
            .where((k) => k.startsWith('appFailure'))
            .toSet();
    final reference = keysOf(
      files.firstWhere((f) => f.path.endsWith('app_en.arb')),
    );
    expect(reference.length, 25); // 24 + appFailureDetailsLabel (LIFE-177c)
    for (final f in files) {
      expect(keysOf(f), reference, reason: f.path);
      final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final k in reference) {
        expect((map[k] as String).trim(), isNotEmpty, reason: '${f.path} $k');
      }
    }
  });
}
