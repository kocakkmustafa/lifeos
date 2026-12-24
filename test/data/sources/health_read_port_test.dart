// L2-152 — the port over the `health` package, against a subclass of the
// package's own class: consent of the read's owner before every call, the
// platform's 0 steps is no record, Apple Health's unknown access and failed
// sheet, Health Connect's refusal, the Watch's sleep stages, values and
// origins as the package gives them; and the DI binding with real providers.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_types.dart';

class _Health extends Health {
  int configured = 0;
  final calls = <String>[];
  bool? has = true;
  bool sheet = true;
  int steps = 0;
  List<HealthDataType>? askedTypes;
  List<HealthDataPoint> points = [];

  @override
  Future<void> configure() async => configured++;

  @override
  Future<bool?> hasPermissions(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    calls.add('has');
    expect(permissions, everyElement(HealthDataAccess.READ));
    expect(permissions, hasLength(types.length));
    return has;
  }

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    calls.add('ask');
    askedTypes = types;
    expect(permissions, everyElement(HealthDataAccess.READ));
    return sheet;
  }

  @override
  Future<int> getTotalStepsInInterval(
    DateTime startTime,
    DateTime endTime, {
    bool includeManualEntry = true,
  }) async {
    calls.add('steps');
    return steps;
  }

  @override
  Future<List<HealthDataPoint>> getHealthDataFromTypes({
    required List<HealthDataType> types,
    Map<HealthDataType, HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    List<RecordingMethod> recordingMethodsToFilter = const [],
    int? limit,
  }) async {
    calls.add('read ${types.map((t) => t.name).join(',')}');
    return points;
  }
}

HealthDataPoint _point(
  String id,
  HealthDataType type,
  HealthValue value, {
  String source = '',
}) => HealthDataPoint(
  uuid: id,
  value: value,
  type: type,
  unit: HealthDataUnit.MINUTE,
  dateFrom: DateTime(2026, 12, 18, 23),
  dateTo: DateTime(2026, 12, 19, 6),
  sourcePlatform: HealthPlatformType.appleHealth,
  sourceDeviceId: 'd',
  sourceId: 's',
  sourceName: source,
);

ConsentEntry _health(String account, {bool granted = true, int day = 20}) =>
    ConsentEntry(
      purpose: ConsentPurpose.health,
      granted: granted,
      textVersion: ConsentPurpose.health.textVersion,
      scopeVersion: ConsentPurpose.health.scopeVersion,
      decidedAt: DateTime(2026, 12, day),
      source: 'test',
      accountId: account,
    );

class _Consents extends ConsentSnapshotNotifier {
  _Consents(this.initial);
  final ConsentSnapshot initial;
  @override
  ConsentSnapshot build() => initial;
}

void main() {
  late _Health h;
  final consented = <String?>{'acct:a', null};
  PackageHealthReadPort port({
    HealthPlatform platform = HealthPlatform.appleHealth,
  }) => PackageHealthReadPort(
    platform: platform,
    consented: consented.contains,
    health: h,
  );
  setUp(() => h = _Health());

  test('no consent of the owner: the platform is never called', () async {
    final p = port();
    await expectLater(
      p.stepsTotal(DateTime(2026), DateTime(2026), owner: 'acct:b'),
      throwsA(isA<HealthConsentMissing>()),
    );
    await expectLater(
      p.samples(
        HealthReadType.sleep,
        DateTime(2026),
        DateTime(2026),
        owner: 'acct:b',
      ),
      throwsA(isA<HealthConsentMissing>()),
    );
    await expectLater(
      p.access({HealthReadType.steps}, owner: 'acct:b'),
      throwsA(isA<HealthConsentMissing>()),
    );
    expect(h.calls, isEmpty);
    expect(h.configured, 0);
  });

  test(
    'steps: the platform total; its 0 is no record; configured once',
    () async {
      final p = port();
      h.steps = 4200;
      expect(
        await p.stepsTotal(DateTime(2026), DateTime(2026), owner: 'acct:a'),
        4200,
      );
      h.steps = 0;
      expect(
        await p.stepsTotal(DateTime(2026), DateTime(2026), owner: 'acct:a'),
        isNull,
      );
      expect(h.configured, 1);
    },
  );

  test('access: Apple Health unknown is granted, Health Connect unknown is '
      'not asked, false is refused', () async {
    h.has = null;
    expect(await port().access({HealthReadType.steps}), {
      HealthReadType.steps: TypeAccess.granted,
    });
    expect(
      await port(
        platform: HealthPlatform.healthConnect,
      ).access({HealthReadType.sleep}, owner: 'acct:a'),
      {HealthReadType.sleep: TypeAccess.notAsked},
    );
    h.has = false;
    expect(await port().access({HealthReadType.workout}), {
      HealthReadType.workout: TypeAccess.refused,
    });
    h.has = true;
    expect(await port().access({HealthReadType.workout}), {
      HealthReadType.workout: TypeAccess.granted,
    });
  });

  test('ask: the Watch sleep stages are asked; a failed Apple sheet is an '
      'error; Health Connect false is refused, true reads access', () async {
    expect(await port().askAccess({HealthReadType.sleep}), {
      HealthReadType.sleep: TypeAccess.granted,
    });
    expect(h.askedTypes, [
      HealthDataType.SLEEP_ASLEEP,
      HealthDataType.SLEEP_LIGHT,
      HealthDataType.SLEEP_DEEP,
      HealthDataType.SLEEP_REM,
    ]);
    h.sheet = false;
    await expectLater(
      port().askAccess({HealthReadType.steps}),
      throwsA(isA<StateError>()),
    );
    final hc = port(platform: HealthPlatform.healthConnect);
    expect(await hc.askAccess({HealthReadType.steps}), {
      HealthReadType.steps: TypeAccess.refused,
    });
    h
      ..sheet = true
      ..has = false;
    expect(await hc.askAccess({HealthReadType.steps}), {
      HealthReadType.steps: TypeAccess.refused,
    });
    expect(h.calls.last, 'has', reason: 'Health Connect tells; it is read');
  });

  test('samples: id, period, numeric value and origin as given', () async {
    h.points = [
      _point(
        'u1',
        HealthDataType.SLEEP_DEEP,
        NumericHealthValue(numericValue: 420),
        source: 'Watch',
      ),
      _point(
        'u2',
        HealthDataType.WORKOUT,
        WorkoutHealthValue(
          workoutActivityType: HealthWorkoutActivityType.RUNNING,
        ),
      ),
    ];
    final s = await port().samples(
      HealthReadType.sleep,
      DateTime(2026, 12, 18),
      DateTime(2026, 12, 19),
      owner: 'acct:a',
    );
    expect(
      h.calls.single,
      'read SLEEP_ASLEEP,SLEEP_LIGHT,SLEEP_DEEP,SLEEP_REM',
    );
    expect(s.map((x) => x.id), ['u1', 'u2']);
    expect(s.first.type, HealthReadType.sleep);
    expect(s.first.from, DateTime(2026, 12, 18, 23));
    expect(s.first.to, DateTime(2026, 12, 19, 6));
    expect(s.first.value, 420);
    expect(s.first.origin, 'Watch');
    expect(s.last.value, isNull);
    expect(s.last.origin, isNull);
  });

  test(
    'Health Connect: the sleep session is asked and read as a session',
    () async {
      final hc = port(platform: HealthPlatform.healthConnect);
      await hc.askAccess({HealthReadType.sleep});
      expect(h.askedTypes, contains(HealthDataType.SLEEP_SESSION));
      h.points = [
        _point(
          's',
          HealthDataType.SLEEP_SESSION,
          NumericHealthValue(numericValue: 420),
        ),
        _point(
          'd',
          HealthDataType.SLEEP_DEEP,
          NumericHealthValue(numericValue: 60),
        ),
        _point(
          'w',
          HealthDataType.SLEEP_AWAKE,
          NumericHealthValue(numericValue: 5),
        ),
      ];
      final s = await hc.samples(
        HealthReadType.sleep,
        DateTime(2026, 12, 18),
        DateTime(2026, 12, 19),
        owner: 'acct:a',
      );
      expect(s.map((x) => (x.id, x.session, x.asleep)), [
        ('s', true, true),
        ('d', false, true),
        ('w', false, false),
      ]);
      expect(h.askedTypes, contains(HealthDataType.SLEEP_AWAKE));
    },
  );

  test('binding: the read asks the consent of its owner, the screen the '
      'active account; a withdrawal stops the next call', () async {
    final c = ProviderContainer(
      overrides: [
        consentSnapshotProvider.overrideWith(
          () => _Consents(ConsentSnapshot([_health('b')])),
        ),
        consentAccountIdProvider.overrideWithValue('a'),
      ],
    );
    addTearDown(c.dispose);
    final p = c.read(
      Provider(
        (ref) => healthReadPortOf(ref, platform: HealthPlatform.appleHealth),
      ),
    );
    expect(p.platform, HealthPlatform.appleHealth);
    // Active account a has no consent: asking from the screen stops.
    await expectLater(
      p.access({HealthReadType.steps}),
      throwsA(isA<HealthConsentMissing>()),
    );
    expect(healthConsentAccountOf('acct:b'), 'b');
    expect(healthConsentAccountOf('guest'), isNull);
    expect(healthConsentAccountOf('acct:'), isNull);
    c
        .read(consentSnapshotProvider.notifier)
        .replace(
          ConsentSnapshot([
            _health('b'),
            _health('b', granted: false, day: 21),
          ]),
        );
    expect(
      healthConsentOf(
        c.read(consentSnapshotProvider),
        'acct:b',
        activeAccount: 'b',
      ),
      isFalse,
    );
  });

  test(
    'bind sets the current port; the adapter with no port is unavailable',
    () async {
      final c = ProviderContainer(
        overrides: [
          consentSnapshotProvider.overrideWith(
            () => _Consents(ConsentSnapshot(const [])),
          ),
          consentAccountIdProvider.overrideWithValue(null),
        ],
      );
      addTearDown(() {
        HealthReadPorts.current = null;
        c.dispose();
      });
      c.read(Provider<void>(bindHealthReadPort));
      expect(HealthReadPorts.current, isA<PackageHealthReadPort>());
      HealthReadPorts.current = null;
      const a = HealthSourceAdapter(
        sourceId: 'healthkit',
        platform: HealthPlatform.appleHealth,
      );
      expect(await a.access({'steps'}), {'steps': TypeAccess.unavailable});
    },
  );
}
