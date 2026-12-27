/// L2-152 — the one thin port over the `health` package for the source
/// strip (requests/L2-151.md section 10 points 1 and 2). It is the only file
/// of this path that imports the package. Every call asks the consent
/// callback first, for the owner the data is read for (never simply the
/// active account): without consent nothing is read and the platform is not
/// called. Errors are thrown, never answered as empty or 0; the adapter turns
/// them into `SourceRead.error`.
library;

import 'package:health/health.dart';

import 'package:lifeos/domain/sources/source_adapter.dart'
    show SourceBlock, SourceGate;
import 'package:lifeos/domain/sources/source_types.dart';

/// Types this path reads: those a kind takes (steps, sleep, workout). Heart
/// rate and weight come when a kind takes them.
enum HealthReadType { steps, sleep, workout }

/// One platform record, in our own terms.
class HealthSample {
  const HealthSample({
    required this.id,
    required this.type,
    required this.from,
    required this.to,
    this.value,
    this.origin,
    this.session = false,
    this.asleep = true,
  });

  /// The platform's record id (stable over reads).
  final String id;
  final HealthReadType type;
  final DateTime from;
  final DateTime to;

  /// The number the platform gives (steps, kg, bpm); null for a session.
  final num? value;

  /// App or device ("Watch"); shown, never used to decide.
  final String? origin;

  /// A whole sleep session (Health Connect), not one of its stages: it
  /// counts only when it has no stage of its own (its stages carry its id).
  final bool session;

  /// False for a stage that is not sleep (awake, out of bed, unknown): it
  /// only tells that its session has stages, and never counts.
  final bool asleep;
}

/// [owner] in every call: the owner the data is read for (`ownerRef`); its
/// consent is the one asked. null = the person at the screen (the active
/// account), only for asking the platform about access.
abstract interface class HealthReadPort {
  /// Apple Health on iOS, Health Connect on Android; null = none here.
  HealthPlatform? get platform;
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> types, {
    String? owner,
  });
  Future<Map<HealthReadType, TypeAccess>> askAccess(Set<HealthReadType> types);

  /// The platform's own total of steps in [from, to) (it removes the doubles
  /// of Watch and phone); null = the platform has none.
  Future<int?> stepsTotal(DateTime from, DateTime to, {required String owner});

  /// Records of [type] in [from, to).
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  });
}

enum HealthPlatform { appleHealth, healthConnect }

/// Set by `lib/app/di` (with the consent of health data); null = no port,
/// the health sources answer unavailable.
abstract final class HealthReadPorts {
  static HealthReadPort? current;
}

/// Consent is off: nothing reached the platform.
class HealthConsentMissing implements Exception {
  const HealthConsentMissing();
}

/// The platform types per read type. Every one is covered by a read
/// permission the app already declares (Android manifest: READ_STEPS,
/// READ_SLEEP, READ_EXERCISE; a guard test holds it).
Map<HealthReadType, List<HealthDataType>> healthPlatformTypes(
  HealthPlatform? platform,
) => {
  HealthReadType.steps: const [HealthDataType.STEPS],
  // The Watch writes its stages (core, deep, REM) as their own types;
  // overlaps are joined by the adapter. Health Connect also has sessions
  // without stages: the session is read too and counts only when no asleep
  // stage lies inside it.
  HealthReadType.sleep: [
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
    if (platform == HealthPlatform.healthConnect) ...[
      HealthDataType.SLEEP_SESSION,
      ..._notAsleep,
    ],
  ],
  HealthReadType.workout: const [HealthDataType.WORKOUT],
};

/// Health Connect stages that are not sleep: read only so that their session
/// is known to have stages (it then never counts whole).
const _notAsleep = [
  HealthDataType.SLEEP_AWAKE,
  HealthDataType.SLEEP_AWAKE_IN_BED,
  HealthDataType.SLEEP_OUT_OF_BED,
  HealthDataType.SLEEP_UNKNOWN,
];

/// The port over the `health` package.
class PackageHealthReadPort implements HealthReadPort, SourceGate {
  PackageHealthReadPort({
    required this.platform,
    required bool Function(String? owner) consented,
    bool Function() signedIn = _yes,
    Health? health,
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
  }) : _consented = consented,
       _signedIn = signedIn,
       _health = health ?? Health();

  @override
  final HealthPlatform? platform;
  final bool Function(String? owner) _consented;
  final bool Function() _signedIn;

  static bool _yes() => true;
  final Health _health;
  late final Map<HealthReadType, List<HealthDataType>> _platformTypes =
      healthPlatformTypes(platform);
  bool _configured = false;

  Future<Health> _ready(String? owner) async {
    if (!_consented(owner)) throw const HealthConsentMissing();
    if (!_configured) {
      await _health.configure();
      _configured = true;
    }
    return _health;
  }

  /// What stands before the platform's sheet: the app's own permission
  /// first (without it the platform is not called), then the store itself.
  @override
  Future<SourceBlock?> blocked() async {
    if (!_consented(null)) {
      return _signedIn() ? SourceBlock.consent : SourceBlock.signIn;
    }
    if (platform == null) return SourceBlock.notHere;
    if (platform != HealthPlatform.healthConnect) return null;
    final status = await (await _ready(null)).getHealthConnectSdkStatus();
    return switch (status) {
      HealthConnectSdkStatus.sdkAvailable => null,
      HealthConnectSdkStatus.sdkUnavailable => SourceBlock.notHere,
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        SourceBlock.needsUpdate,
      null => throw StateError('store status unknown'),
    };
  }

  @override
  Future<void> getStore() => _health.installHealthConnect();

  List<HealthDataType> _of(Set<HealthReadType> types) => [
    for (final t in types) ..._platformTypes[t]!,
  ];

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> types, {
    String? owner,
  }) async {
    final h = await _ready(owner);
    final out = <HealthReadType, TypeAccess>{};
    for (final t in types) {
      final has = await h.hasPermissions(
        _platformTypes[t]!,
        permissions: [
          for (final _ in _platformTypes[t]!) HealthDataAccess.READ,
        ],
      );
      // Apple Health never tells whether a read was allowed (null): a
      // refused type simply gives no records (no data, never 0).
      out[t] = switch (has) {
        true => TypeAccess.granted,
        false => TypeAccess.refused,
        null when platform == HealthPlatform.appleHealth => TypeAccess.granted,
        null => TypeAccess.notAsked,
      };
    }
    return out;
  }

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(
    Set<HealthReadType> types,
  ) async {
    final h = await _ready(null);
    final list = _of(types);
    final ok = await h.requestAuthorization(
      list,
      permissions: [for (final _ in list) HealthDataAccess.READ],
    );
    // On Apple Health false is an error of the sheet, not a refusal.
    if (!ok && platform == HealthPlatform.appleHealth) {
      throw StateError('authorization sheet failed');
    }
    if (!ok) return {for (final t in types) t: TypeAccess.refused};
    if (platform == HealthPlatform.appleHealth) {
      return {for (final t in types) t: TypeAccess.granted};
    }
    try {
      return await access(types);
    } on Object {
      // The sheet was answered; the read that follows asks again.
      return {for (final t in types) t: TypeAccess.notAsked};
    }
  }

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    final n = await (await _ready(owner)).getTotalStepsInInterval(from, to);
    // The package answers 0 for "no data": no record, never a 0.
    return n > 0 ? n : null;
  }

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    final points = await (await _ready(owner)).getHealthDataFromTypes(
      types: _platformTypes[type]!,
      startTime: from,
      endTime: to,
    );
    return [
      for (final p in points)
        HealthSample(
          id: p.uuid,
          type: type,
          from: p.dateFrom,
          to: p.dateTo,
          value: p.value is NumericHealthValue
              ? (p.value as NumericHealthValue).numericValue
              : null,
          origin: p.sourceName.isEmpty ? null : p.sourceName,
          session: p.type == HealthDataType.SLEEP_SESSION,
          asleep: !_notAsleep.contains(p.type),
        ),
    ];
  }
}
