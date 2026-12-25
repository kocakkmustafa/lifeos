// L2-154 — the health read port is bound at the start of the app behind the
// strip's switch: off (as in release) it stays unbound and every health
// source answers unavailable; on, the port asks the consent of its owner at
// every call. The start screen makes the call right after the write gate
// starts (red without the line).
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/domain/sources/source_types.dart';

class _Consents extends ConsentSnapshotNotifier {
  _Consents(this.initial);
  final ConsentSnapshot initial;
  @override
  ConsentSnapshot build() => initial;
}

void main() {
  late ProviderContainer c;

  setUp(() {
    HealthReadPorts.current = null;
    c = ProviderContainer(
      overrides: [
        consentSnapshotProvider.overrideWith(
          () => _Consents(ConsentSnapshot(const [])),
        ),
        consentAccountIdProvider.overrideWithValue('a'),
      ],
    );
  });

  tearDown(() {
    HealthReadPorts.current = null;
    c.dispose();
  });

  test('the switch is off in this build', () {
    expect(kSourceStrip, isFalse);
  });

  test(
    'off: the port stays unbound and a health source is unavailable',
    () async {
      startHealthReadPort(c.read);
      expect(HealthReadPorts.current, isNull);
      startHealthReadPort(c.read, on: false);
      expect(HealthReadPorts.current, isNull);
      const a = HealthSourceAdapter(
        sourceId: 'healthkit',
        platform: HealthPlatform.appleHealth,
      );
      expect(await a.access({'steps'}), {'steps': TypeAccess.unavailable});
    },
  );

  test('on: the port is bound and asks the consent at the call; without '
      'it nothing is read', () async {
    startHealthReadPort(c.read, on: true, platform: HealthPlatform.appleHealth);
    final p = HealthReadPorts.current;
    expect(p, isA<PackageHealthReadPort>());
    expect(p!.platform, HealthPlatform.appleHealth);
    await expectLater(
      p.access({HealthReadType.steps}),
      throwsA(isA<HealthConsentMissing>()),
    );
  });

  test('the start screen binds it right after the write gate starts', () {
    final src = File(
      'lib/features/system/recovery/boot_screen.dart',
    ).readAsStringSync();
    final gate = src.indexOf('unawaited(startWriteGateRuntime(db));');
    final call =
        RegExp(
          r'^\s*startHealthReadPort\(\s*ProviderScope\.containerOf\(context, listen: false\)\.read,?\s*\);',
          multiLine: true,
        ).firstMatch(src)?.start ??
        -1;
    expect(gate, greaterThan(0));
    expect(call, greaterThan(gate));
    expect('startHealthReadPort('.allMatches(src).length, 1);
  });
}
