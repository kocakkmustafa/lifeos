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

  test('rate limit with Retry-After names the wait (LIFE-177g)', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final tr = lookupAppLocalizations(const Locale('tr'));
    const wait = RateLimitedFailure(retryAfter: Duration(seconds: 30));
    const one = RateLimitedFailure(retryAfter: Duration(seconds: 1));
    expect(
      appFailureMessage(en, wait).action,
      'Try again in about 30 seconds.',
    );
    expect(appFailureMessage(en, one).action, 'Try again in about 1 second.');
    expect(
      appFailureMessage(tr, wait).action,
      'Yaklaşık 30 saniye sonra tekrar dene.',
    );
    expect(appFailureMessage(en, wait).canRetry, isTrue);
    // No wait known: the old text, unchanged.
    expect(
      appFailureMessage(en, const RateLimitedFailure()).action,
      'Wait a moment, then try again.',
    );
    expect(
      appFailureMessage(tr, const RateLimitedFailure()).action,
      'Biraz bekleyip tekrar dene.',
    );
  });

  test('a wait of two minutes or more reads in whole minutes (L2-115)', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final tr = lookupAppLocalizations(const Locale('tr'));
    String action(AppLocalizations loc, int seconds) => appFailureMessage(
      loc,
      RateLimitedFailure(retryAfter: Duration(seconds: seconds)),
    ).action;
    expect(action(en, 119), 'Try again in about 119 seconds.');
    expect(action(en, 120), 'Try again in about 2 minutes.');
    expect(action(en, 121), 'Try again in about 3 minutes.');
    expect(action(en, 570), 'Try again in about 10 minutes.');
    expect(action(en, 600), 'Try again in about 10 minutes.');
    expect(action(tr, 300), 'Yaklaşık 5 dakika sonra tekrar dene.');
    for (final locale in AppLocalizations.supportedLocales) {
      final loc = lookupAppLocalizations(locale);
      final minutes = action(loc, 570);
      expect(minutes, contains('10'), reason: '$locale');
      expect(minutes, isNot(action(loc, 119)), reason: '$locale');
    }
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
    // 24 + appFailureDetailsLabel (LIFE-177c) + RateLimitedActionAfter (177g)
    // + RateLimitedActionAfterMinutes (L2-115)
    expect(reference.length, 27);
    for (final f in files) {
      expect(keysOf(f), reference, reason: f.path);
      final map = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final k in reference) {
        expect((map[k] as String).trim(), isNotEmpty, reason: '${f.path} $k');
      }
    }
  });
}
